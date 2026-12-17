#!/usr/bin/env python3
"""Check the quoted passages in a rule against the sources they quote.

    python3 check_quotations.py RULE_DIR --sources DIR     check against files already in DIR
    python3 check_quotations.py RULE_DIR                   download each source, then check
    python3 check_quotations.py RULE_DIR --sources DIR --record
                                                           also write the hashes and today's
                                                           date into RULE_DIR/sources.json
    python3 check_quotations.py RULE_DIR --check-file FILE check quoted passages in FILE against RULE_DIR
    python3 check_quotations.py --dump-redline PDF         print page text with ~~deleted~~ / ++inserted++
    python3 check_quotations.py --watch REPORT             download and check every rule that
                                                           has a sources.json, and write what
                                                           was found to the file REPORT

Every passage in double quotation marks in the rule's files is a quotation from one of the
rule's sources, named in RULE_DIR/sources.json. Each one must be found, word for word, in a
source, and each source must still be the file that was read. For a web page, what must not
have changed is the text of its own content (see content_text): a new menu or footer is not
a change, and nor is the day's date in legislation.gov.uk's status line (see undated).
Quotations are looked for in the whole page. Words a source prints as struck through are
treated as deleted and cannot be quoted; a quotation that only matches with them is reported
as including struck-through text. Exit 0 when every quotation is found
and no source has changed; 1 otherwise; 2 for a usage error or a broken sources.json.

--watch is what the weekly workflow runs (.github/workflows/watch-sources.yml). Its report
keeps two things apart: what needs a person (a source that has changed, a quotation no
longer found, an address that no longer answers, a record that needs putting right) and
what could not be fetched this time, which is not a change: some publishers refuse requests
from GitHub's machines. With --watch the exit is 0 when there is nothing to report, 1 when
something needs a person, 3 when the only thing to report is a source that could not be
fetched, and 2 when the check itself could not run.
"""

from __future__ import annotations

import argparse
import concurrent.futures
import dataclasses
import datetime
import hashlib
import json
import math
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import unicodedata
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
from typing import Callable

USER_AGENT = "Mozilla/5.0 (compatible; check_quotations)"
DROPPED_TAGS = ("script", "style", "noscript")
STRUCK_TAGS = ("del", "s", "strike")
VOID_TAGS = frozenset(
    {
        "area",
        "base",
        "br",
        "col",
        "embed",
        "hr",
        "img",
        "input",
        "link",
        "meta",
        "param",
        "source",
        "track",
        "wbr",
    }
)
LINE_THROUGH_RE = re.compile(r"text-decoration[^;]*line-through", re.I)
FIXED_MARKS = {
    "\u2018": "'",
    "\u2019": "'",
    "\u201a": "'",
    "\u201b": "'",
    "\u201c": '"',
    "\u201d": '"',
    "\u201e": '"',
    "\u201f": '"',
    "\u2010": "-",
    "\u2011": "-",
    "\u2012": "-",
    "\u2013": "-",
    "\u2014": "-",
    "\u2015": "-",
    "\u2212": "-",
    "\u00ad": "",
    "\u200b": "",
    "\u200c": "",
    "\u200d": "",
    "\ufeff": "",
}
ELLIPSIS = re.compile(r"\s*(?:\.\.\.|\u2026)\s*")
# The most characters an ellipsis may stand for. The parts of one quotation must come from
# one passage, not from places far apart in a long document.
MOST_LEFT_OUT = 600
# The largest source that is downloaded, in bytes.
LARGEST_SOURCE = 64 * 1024 * 1024
# On a provision with changes still to come into force, legislation.gov.uk says inside the
# page's own content that it "is up to date with all changes known to be in force on or
# before" the day the page is fetched. That date moves every day and the provision does not.
STATUS_LINE_DATE = re.compile(
    r"(is up to date with all changes known to be in force on or before) \d{1,2} [A-Z][a-z]+ \d{4}"
)


class MissingTool(Exception):
    """Raised when a tool the script needs is not installed."""


def normalise(text: str) -> str:
    """One spelling for the many ways a page or a rule writes the same words."""
    text = unicodedata.normalize("NFKC", text)
    for mark, replacement in FIXED_MARKS.items():
        text = text.replace(mark, replacement)
    return re.sub(r"\s+", " ", text).strip()


class _PageText(HTMLParser):
    """Collects the text of a page, keeping a space where each tag was. Given `wanted`, it
    collects only what is inside the elements that `wanted` picks out."""

    def __init__(
        self, wanted: Callable[[str, dict], bool] | None = None, drop_struck: bool = True
    ) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []
        self.drop_struck = drop_struck
        self.skip_stack: list[tuple[str, bool]] = []
        self.skip_count = 0
        self.wanted = wanted
        self.element = ""  # the name of the picked element we are inside
        self.depth = 0  # how many elements of that name are open, counting it

    def keep(self, text: str) -> None:
        if self.wanted is None or self.depth:
            self.parts.append(text)

    def set_cdata_mode(self, elem: str, **options: bool) -> None:
        """Read only script and style as raw text, whichever Python runs this.

        Later releases also do it inside <title> and others, which leaves the tags of a
        legislation.gov.uk <Title> in the text and gives one file two different hashes.
        """
        if elem in ("script", "style"):
            super().set_cdata_mode(elem, **options)

    def _is_skipped_tag(self, tag: str, attrs_dict: dict[str, str | None]) -> bool:
        if tag in DROPPED_TAGS:
            return True
        if not self.drop_struck:
            return False
        if tag in STRUCK_TAGS:
            return True
        style = attrs_dict.get("style") or ""
        return bool(LINE_THROUGH_RE.search(style))

    def handle_starttag(self, tag: str, attrs: list) -> None:
        attrs_dict = dict(attrs)
        if tag not in VOID_TAGS:
            skipped = self._is_skipped_tag(tag, attrs_dict)
            self.skip_stack.append((tag, skipped))
            if skipped:
                self.skip_count += 1
        if self.depth:
            self.depth += tag == self.element
        elif self.wanted and self.wanted(tag, attrs_dict):
            self.element, self.depth = tag, 1
        self.keep(" ")

    def handle_startendtag(self, tag: str, attrs: list) -> None:
        if self.depth and tag == self.element:
            # Self-closing picked element: never happens on main/div, safe to ignore depth change.
            pass
        self.keep(" ")

    def handle_endtag(self, tag: str) -> None:
        if tag not in VOID_TAGS:
            for idx in range(len(self.skip_stack) - 1, -1, -1):
                if self.skip_stack[idx][0] == tag:
                    for _, was_skipped in self.skip_stack[idx:]:
                        if was_skipped:
                            self.skip_count -= 1
                    del self.skip_stack[idx:]
                    break
        self.keep(" ")
        if self.depth and tag == self.element:
            self.depth -= 1

    def handle_data(self, data: str) -> None:
        if self.skip_count == 0:
            self.keep(data)


def page_text(
    raw: bytes, wanted: Callable[[str, dict], bool] | None = None, *, drop_struck: bool = True
) -> str:
    """The text of a web page: tags to spaces, entities unescaped, script/style (and struck-through
    elements when drop_struck is True) dropped."""
    parser = _PageText(wanted, drop_struck=drop_struck)
    parser.feed(raw.decode("utf-8", errors="replace"))
    parser.close()
    return "".join(parser.parts)


def is_main(tag: str, attrs: dict) -> bool:
    return tag == "main"


def is_title_banner(tag: str, attrs: dict) -> bool:
    """The Payment Systems Regulator's title block, which sits above <main>: the heading
    and, for a publication, its date, its size and the link to it."""
    return "m-banner__content" in (attrs.get("class") or "").split()


def is_content_div(tag: str, attrs: dict) -> bool:
    return tag == "div" and attrs.get("id") == "content"


def content_text(raw: bytes, *, drop_struck: bool = True) -> str:
    """The text of a web page's own content, without the site's menus and footer: what is
    inside <main>, with the title block where a site puts that above it; on a page with no
    <main> (legislation.gov.uk), what is inside <div id="content">; and the whole page
    where there is neither."""
    main = page_text(raw, is_main, drop_struck=drop_struck)
    if main.strip():
        return page_text(raw, is_title_banner, drop_struck=drop_struck) + main
    return page_text(raw, is_content_div, drop_struck=drop_struck).strip() or page_text(
        raw, drop_struck=drop_struck
    )


@dataclasses.dataclass
class WordBox:
    """One word extracted from a PDF page with its bounding box."""

    text: str
    x0: float
    y0: float
    x1: float
    y1: float


@dataclasses.dataclass
class HBar:
    """One horizontal line or thin filled rectangle in a PDF page."""

    x0: float
    x1: float
    y_mid: float
    height: float


@dataclasses.dataclass
class PageRedline:
    """Cleaned, raw, and redline-annotated text for a single PDF page."""

    page_num: int
    clean_text: str
    raw_text: str
    redline_text: str
    struck_words: list[str]


def _require_pdf_tools() -> None:
    if shutil.which("pdftotext") is None or shutil.which("pdftocairo") is None:
        raise MissingTool(
            "pdftotext and pdftocairo are needed to read PDF sources: brew install poppler"
        )


def _strip_ns(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


_XML_INVALID_CTRL_RE = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\ufffe\uffff]")


def extract_pdf_word_pages(path: Path, layout: bool = True) -> list[list[WordBox]]:
    """Extract per-page word bounding boxes from a PDF via pdftotext -bbox[-layout]."""
    _require_pdf_tools()
    flag = "-bbox-layout" if layout else "-bbox"
    done = subprocess.run(["pdftotext", flag, str(path), "-"], capture_output=True, check=False)
    if done.returncode != 0:
        err = done.stderr.decode("utf-8", errors="replace").strip()
        raise ValueError(f"pdftotext {flag} failed for {path}: {err}")
    xml_text = _XML_INVALID_CTRL_RE.sub("", done.stdout.decode("utf-8", errors="replace"))
    root = ET.fromstring(xml_text)
    pages: list[list[WordBox]] = []
    for elem in root.iter():
        if _strip_ns(elem.tag) != "page":
            continue
        words: list[WordBox] = []
        for sub in elem.iter():
            if _strip_ns(sub.tag) != "word":
                continue
            text = (sub.text or "").strip()
            if not text:
                continue
            words.append(
                WordBox(
                    text=text,
                    x0=float(sub.attrib["xMin"]),
                    y0=float(sub.attrib["yMin"]),
                    x1=float(sub.attrib["xMax"]),
                    y1=float(sub.attrib["yMax"]),
                )
            )
        pages.append(words)
    return pages


_IDENTITY_MATRIX = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
_TRANSFORM_RE = re.compile(r"([a-zA-Z]+)\s*\(([^)]*)\)")
_PATH_TOKEN_RE = re.compile(r"[MLHVCSQTAZmlhvcsqtaz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?")
_CURVE_CMDS = frozenset("CcQqAaSsTt")


def _mul_matrix(
    m1: tuple[float, float, float, float, float, float],
    m2: tuple[float, float, float, float, float, float],
) -> tuple[float, float, float, float, float, float]:
    a1, b1, c1, d1, e1, f1 = m1
    a2, b2, c2, d2, e2, f2 = m2
    return (
        a1 * a2 + c1 * b2,
        b1 * a2 + d1 * b2,
        a1 * c2 + c1 * d2,
        b1 * c2 + d1 * d2,
        a1 * e2 + c1 * f2 + e1,
        b1 * e2 + d1 * f2 + f1,
    )


def _apply_matrix(
    m: tuple[float, float, float, float, float, float], x: float, y: float
) -> tuple[float, float]:
    a, b, c, d, e, f = m
    return (a * x + c * y + e, b * x + d * y + f)


def _parse_transform(
    attr: str | None,
) -> tuple[float, float, float, float, float, float]:
    if not attr:
        return _IDENTITY_MATRIX
    mat = _IDENTITY_MATRIX
    for name, raw_args in _TRANSFORM_RE.findall(attr):
        nums = [float(v) for v in re.split(r"[\s,]+", raw_args.strip()) if v]
        kind = name.lower()
        step = _IDENTITY_MATRIX
        if kind == "matrix" and len(nums) == 6:
            step = (nums[0], nums[1], nums[2], nums[3], nums[4], nums[5])
        elif kind == "translate":
            tx = nums[0]
            ty = nums[1] if len(nums) > 1 else 0.0
            step = (1.0, 0.0, 0.0, 1.0, tx, ty)
        elif kind == "scale":
            sx = nums[0]
            sy = nums[1] if len(nums) > 1 else sx
            step = (sx, 0.0, 0.0, sy, 0.0, 0.0)
        elif kind == "rotate" and nums:
            rad = math.radians(nums[0])
            cos_a, sin_a = math.cos(rad), math.sin(rad)
            rot = (cos_a, sin_a, -sin_a, cos_a, 0.0, 0.0)
            if len(nums) == 3:
                cx, cy = nums[1], nums[2]
                step = _mul_matrix(
                    (1.0, 0.0, 0.0, 1.0, cx, cy),
                    _mul_matrix(rot, (1.0, 0.0, 0.0, 1.0, -cx, -cy)),
                )
            else:
                step = rot
        mat = _mul_matrix(mat, step)
    return mat


def _parse_svg_path_points(d: str) -> list[tuple[float, float]] | None:
    """Return vertices of a straight-segment SVG path, or None if it uses curves."""
    tokens = _PATH_TOKEN_RE.findall(d)
    if not tokens:
        return None
    pts: list[tuple[float, float]] = []
    cmd = ""
    i = 0
    cx = cy = sx = sy = 0.0
    while i < len(tokens):
        tok = tokens[i]
        if tok.isalpha():
            cmd = tok
            i += 1
            if cmd in _CURVE_CMDS:
                return None
            if cmd in ("Z", "z"):
                cx, cy = sx, sy
            continue
        if not cmd:
            return None
        if cmd in ("M", "m", "L", "l"):
            if i + 1 >= len(tokens):
                break
            x, y = float(tokens[i]), float(tokens[i + 1])
            i += 2
            if cmd in ("m", "l"):
                cx += x
                cy += y
            else:
                cx, cy = x, y
            if cmd in ("M", "m"):
                sx, sy = cx, cy
                cmd = "L" if cmd == "M" else "l"
            pts.append((cx, cy))
        elif cmd in ("H", "h"):
            x = float(tokens[i])
            i += 1
            cx = cx + x if cmd == "h" else x
            pts.append((cx, cy))
        elif cmd in ("V", "v"):
            y = float(tokens[i])
            i += 1
            cy = cy + y if cmd == "v" else y
            pts.append((cx, cy))
        else:
            return None
    return pts if len(pts) >= 2 else None


def _style_value(attrib: dict[str, str], prop: str) -> str | None:
    if prop in attrib:
        return attrib[prop]
    style = attrib.get("style") or ""
    match = re.search(rf"(?:^|;)\s*{re.escape(prop)}\s*:\s*([^;]+)", style, re.I)
    return match.group(1).strip() if match else None


def extract_svg_page_geometry(path: Path, page_num: int) -> tuple[list[HBar], list[tuple[float, float]]]:
    """Extract horizontal thin bars (HBar) and glyph baseline points from one PDF page via pdftocairo."""
    _require_pdf_tools()
    done = subprocess.run(
        ["pdftocairo", "-svg", "-f", str(page_num), "-l", str(page_num), str(path), "-"],
        capture_output=True,
        check=False,
    )
    if done.returncode != 0:
        err = done.stderr.decode("utf-8", errors="replace").strip()
        raise ValueError(f"pdftocairo -svg failed on {path} page {page_num}: {err}")
    svg_text = _XML_INVALID_CTRL_RE.sub("", done.stdout.decode("utf-8", errors="replace"))
    root = ET.fromstring(svg_text)
    bars: list[HBar] = []
    glyphs: list[tuple[float, float]] = []

    def walk(
        node: ET.Element,
        mat: tuple[float, float, float, float, float, float],
        in_defs: bool,
        cur_fill: str,
        cur_stroke: str,
        cur_width: float,
    ) -> None:
        tag = _strip_ns(node.tag)
        if in_defs or tag == "defs":
            return
        local_mat = _mul_matrix(mat, _parse_transform(node.attrib.get("transform")))
        fill = _style_value(node.attrib, "fill") or cur_fill
        stroke = _style_value(node.attrib, "stroke") or cur_stroke
        width_raw = _style_value(node.attrib, "stroke-width")
        try:
            stroke_w = float(width_raw) if width_raw else cur_width
        except ValueError:
            stroke_w = cur_width
        # The stroke is as thick on the page as the transform makes it.
        painted = stroke_w * math.sqrt(abs(local_mat[0] * local_mat[3] - local_mat[1] * local_mat[2]))
        if tag == "use":
            x_raw = node.attrib.get("x")
            y_raw = node.attrib.get("y")
            if x_raw is not None and y_raw is not None:
                glyphs.append(_apply_matrix(local_mat, float(x_raw), float(y_raw)))
        elif tag == "path":
            has_paint = fill.lower() != "none" or stroke.lower() != "none"
            d = node.attrib.get("d")
            if has_paint and d:
                pts = _parse_svg_path_points(d)
                if pts is not None:
                    tpts = [_apply_matrix(local_mat, px, py) for px, py in pts]
                    xs = [p[0] for p in tpts]
                    ys = [p[1] for p in tpts]
                    bx0, bx1 = min(xs), max(xs)
                    by0, by1 = min(ys), max(ys)
                    width = bx1 - bx0
                    height = by1 - by0
                    if stroke.lower() != "none":
                        height += painted
                    if width >= 1.5 and height <= 2.5:
                        bars.append(HBar(bx0, bx1, (by0 + by1) / 2.0, height))
        elif tag == "rect":
            has_paint = fill.lower() != "none" or stroke.lower() != "none"
            if has_paint:
                rx = float(node.attrib.get("x", "0"))
                ry = float(node.attrib.get("y", "0"))
                rw = float(node.attrib.get("width", "0"))
                rh = float(node.attrib.get("height", "0"))
                corners = [
                    _apply_matrix(local_mat, rx, ry),
                    _apply_matrix(local_mat, rx + rw, ry),
                    _apply_matrix(local_mat, rx, ry + rh),
                    _apply_matrix(local_mat, rx + rw, ry + rh),
                ]
                xs = [p[0] for p in corners]
                ys = [p[1] for p in corners]
                bx0, bx1 = min(xs), max(xs)
                by0, by1 = min(ys), max(ys)
                if (bx1 - bx0) >= 1.5 and (by1 - by0) <= 2.5:
                    bars.append(HBar(bx0, bx1, (by0 + by1) / 2.0, by1 - by0))
        elif tag == "line":
            if stroke.lower() != "none":
                p1 = _apply_matrix(
                    local_mat, float(node.attrib.get("x1", "0")), float(node.attrib.get("y1", "0"))
                )
                p2 = _apply_matrix(
                    local_mat, float(node.attrib.get("x2", "0")), float(node.attrib.get("y2", "0"))
                )
                bx0, bx1 = min(p1[0], p2[0]), max(p1[0], p2[0])
                by0, by1 = min(p1[1], p2[1]), max(p1[1], p2[1])
                if (bx1 - bx0) >= 1.5 and (by1 - by0) + painted <= 2.5:
                    bars.append(HBar(bx0, bx1, (by0 + by1) / 2.0, by1 - by0 + painted))
        for child in node:
            walk(child, local_mat, False, fill, stroke, stroke_w)

    walk(root, _IDENTITY_MATRIX, False, "black", "none", 1.0)
    return bars, glyphs


def _merged_overlap(x0: float, x1: float, bars: list[HBar]) -> float:
    intervals = sorted((max(x0, b.x0), min(x1, b.x1)) for b in bars if min(x1, b.x1) > max(x0, b.x0))
    if not intervals:
        return 0.0
    total = 0.0
    cur_s, cur_e = intervals[0]
    for s, e in intervals[1:]:
        if s <= cur_e:
            cur_e = max(cur_e, e)
        else:
            total += cur_e - cur_s
            cur_s, cur_e = s, e
    return total + (cur_e - cur_s)


def _char_intervals(
    word: WordBox, glyphs: list[tuple[float, float]]
) -> list[tuple[float, float]]:
    n = len(word.text)
    if n == 0:
        return []
    if n == 1:
        return [(word.x0, word.x1)]
    pts = sorted(
        (gx, gy)
        for gx, gy in glyphs
        if word.x0 - 1.5 <= gx <= word.x1 + 1.5 and word.y0 <= gy <= word.y1 + 2.0
    )
    if len(pts) >= n:
        # Filter to glyphs near the median baseline so superscripts/nearby lines don't shift indices.
        if len(pts) > n:
            y_med = statistics.median(p[1] for p in pts)
            near = [p for p in pts if abs(p[1] - y_med) <= 2.5]
            if len(near) >= n:
                pts = near
        pts = pts[:n]
        xs = [p[0] for p in pts]
        intervals: list[tuple[float, float]] = []
        for idx in range(n):
            cx0 = xs[idx]
            cx1 = xs[idx + 1] if idx + 1 < n else max(word.x1, cx0 + 1.0)
            intervals.append((cx0, max(cx0, cx1)))
        return intervals
    step = (word.x1 - word.x0) / n
    return [(word.x0 + i * step, word.x0 + (i + 1) * step) for i in range(n)]


def _format_marked_runs(text: str, marks: list[str]) -> str:
    out: list[str] = []
    i = 0
    while i < len(text):
        kind = marks[i]
        j = i + 1
        while j < len(text) and marks[j] == kind:
            j += 1
        seg = text[i:j]
        if kind == "strike":
            out.append(f"~~{seg}~~")
        elif kind == "under":
            out.append(f"++{seg}++")
        else:
            out.append(seg)
        i = j
    return "".join(out)


DASHES = "-\u2010\u2011\u2012\u2013\u2014\u2015\u2212"


def _is_own_glyph(bar: HBar, x0: float, x1: float) -> bool:
    """Whether a bar lies within the extent x0..x1 of a dash: then it is the dash itself."""
    return bar.x0 >= x0 - 1.5 and bar.x1 <= x1 + 1.5


def _join_word_tokens(tokens: list[tuple[WordBox, str]], hyphens: str = "space") -> str:
    """Join `(WordBox, text)` tokens, omitting spaces when adjacent words touch on one line
    (e.g. pdftotext splitting an italic word from a trailing upright comma).

    A word that ends with a hyphen at the end of a line, followed by a word that starts with
    a lower-case letter, is joined to it with no space when `hyphens` is "keep", and with the
    hyphen removed when it is "drop"; with "space" nothing is joined."""
    if not tokens:
        return ""
    parts = [tokens[0][1]]
    prev_box = tokens[0][0]
    for box, text in tokens[1:]:
        same_line = min(prev_box.y1, box.y1) - max(prev_box.y0, box.y0) > 0
        gap = box.x0 - prev_box.x1
        if same_line and -1.5 <= gap <= 0.8:
            parts.append(text)
        elif (
            hyphens != "space"
            and not same_line
            and parts[-1].endswith("-")
            and len(parts[-1]) > 1
            and text[:1].islower()
        ):
            if hyphens == "drop":
                parts[-1] = parts[-1][:-1]
            parts.append(text)
        else:
            parts.append(" ")
            parts.append(text)
        prev_box = box
    return "".join(parts)


def clean_pdf_page(
    words: list[WordBox],
    bars: list[HBar],
    glyphs: list[tuple[float, float]],
    hyphens: str = "space",
) -> tuple[str, str, list[str]]:
    """Classify struck-through and underlined words on one PDF page.
    `hyphens` is as for _join_word_tokens, for the clean text.

    Returns `(normalised_clean_text, redline_annotated_text, struck_words)`.
    """
    clean_tokens: list[tuple[WordBox, str]] = []
    redline_tokens: list[tuple[WordBox, str]] = []
    struck_words: list[str] = []

    for word in words:
        ww = word.x1 - word.x0
        wh = word.y1 - word.y0
        if ww <= 0 or wh <= 0:
            clean_tokens.append((word, word.text))
            redline_tokens.append((word, word.text))
            continue

        word_glyphs = [
            gy
            for gx, gy in glyphs
            if word.x0 - 1.5 <= gx <= word.x1 + 1.5 and word.y0 <= gy <= word.y1 + 2.0
        ]
        y_base = statistics.median(word_glyphs) if word_glyphs else None

        strike_bars: list[HBar] = []
        under_bars: list[HBar] = []
        for bar in bars:
            overlap = min(word.x1, bar.x1) - max(word.x0, bar.x0)
            if overlap <= 0.5:
                continue
            if word.y0 + 0.25 * wh <= bar.y_mid <= word.y0 + 0.76 * wh and (
                y_base is None or bar.y_mid <= y_base - 0.5
            ):
                strike_bars.append(bar)
            elif word.y0 + 0.78 * wh <= bar.y_mid <= word.y1 + 3.0 and (
                y_base is None or bar.y_mid >= y_base + 0.3
            ):
                under_bars.append(bar)

        if all(ch in DASHES for ch in word.text):
            # A dash drawn as a small vector shape: the bar is the glyph, not a strike.
            strike_bars = [b for b in strike_bars if not _is_own_glyph(b, word.x0, word.x1)]
        strike_w = _merged_overlap(word.x0, word.x1, strike_bars) if strike_bars else 0.0
        under_w = _merged_overlap(word.x0, word.x1, under_bars) if under_bars else 0.0

        if len(word.text) == 1 and strike_w > 0.5:
            redline_tokens.append((word, f"~~{word.text}~~"))
            struck_words.append(word.text)
        elif strike_w > 0.5:
            intervals = _char_intervals(word, glyphs)
            marks: list[str] = []
            clean_chars: list[str] = []
            struck_chars: list[str] = []
            for ch, (cx0, cx1) in zip(word.text, intervals):
                mid = (cx0 + cx1) / 2.0
                if any(
                    b.x0 - 0.3 <= mid <= b.x1 + 0.3
                    and not (ch in DASHES and _is_own_glyph(b, cx0, cx1))
                    for b in strike_bars
                ):
                    marks.append("strike")
                    struck_chars.append(ch)
                else:
                    clean_chars.append(ch)
                    if any(b.x0 - 0.3 <= mid <= b.x1 + 0.3 for b in under_bars):
                        marks.append("under")
                    else:
                        marks.append("plain")
            kept = "".join(clean_chars)
            if kept and marks[0] == "strike" and kept[0] in ",.;:" and clean_tokens and (
                min(clean_tokens[-1][0].y1, word.y1) - max(clean_tokens[-1][0].y0, word.y0) > 0
            ):
                # Punctuation left after a struck word follows the word before it.
                clean_tokens[-1] = (clean_tokens[-1][0], clean_tokens[-1][1] + kept)
            elif kept:
                clean_tokens.append((word, kept))
            redline_tokens.append((word, _format_marked_runs(word.text, marks)))
            if struck_chars:
                struck_words.append("".join(struck_chars))
        else:
            clean_tokens.append((word, word.text))
            if under_w / ww >= 0.70 or (len(word.text) == 1 and under_w > 0.5):
                redline_tokens.append((word, f"++{word.text}++"))
            elif under_w > 0.5:
                intervals = _char_intervals(word, glyphs)
                marks = [
                    "under"
                    if any(b.x0 - 0.3 <= (cx0 + cx1) / 2.0 <= b.x1 + 0.3 for b in under_bars)
                    else "plain"
                    for cx0, cx1 in intervals
                ]
                redline_tokens.append((word, _format_marked_runs(word.text, marks)))
            else:
                redline_tokens.append((word, word.text))

    return (
        normalise(_join_word_tokens(clean_tokens, hyphens)),
        _join_word_tokens(redline_tokens),
        struck_words,
    )


class PdfCorpus:
    """Lazy, strikethrough-aware PDF text store for a single PDF source.

    Each page has three readings, one for each way of taking a hyphen at the end of a line
    (see _join_word_tokens): left alone, joined with the hyphen kept, and joined with it
    removed."""

    HYPHENS = ("space", "keep", "drop")

    def __init__(self, path: Path) -> None:
        self.path = path
        self._layout_pages = extract_pdf_word_pages(path, layout=True)
        self._nolayout_pages: list[list[WordBox]] | None = None
        self._raw_cache: dict[tuple[bool, str], list[str]] = {}
        self._svg_cache: dict[int, tuple[list[HBar], list[tuple[float, float]]]] = {}
        self._clean_cache: dict[tuple[bool, str, int], str] = {}

    def page_count(self) -> int:
        return len(self._layout_pages)

    def _geometry(self, idx: int) -> tuple[list[HBar], list[tuple[float, float]]]:
        if idx not in self._svg_cache:
            self._svg_cache[idx] = extract_svg_page_geometry(self.path, idx + 1)
        return self._svg_cache[idx]

    def _words(self, layout: bool) -> list[list[WordBox]]:
        if layout:
            return self._layout_pages
        if self._nolayout_pages is None:
            self._nolayout_pages = extract_pdf_word_pages(self.path, layout=False)
        return self._nolayout_pages

    @staticmethod
    def _ends_in_hyphen(words: list[WordBox]) -> bool:
        return any(w.text.endswith("-") and len(w.text) > 1 for w in words)

    def _clean_page(self, idx: int, layout: bool, hyphens: str = "space") -> str:
        key = (layout, hyphens, idx)
        if key in self._clean_cache:
            return self._clean_cache[key]
        pages = self._words(layout)
        words = pages[idx] if idx < len(pages) else []
        if hyphens != "space" and not self._ends_in_hyphen(words):
            clean = self._clean_page(idx, layout)
        else:
            bars, glyphs = self._geometry(idx)
            clean, _, _ = clean_pdf_page(words, bars, glyphs, hyphens)
        self._clean_cache[key] = clean
        return clean

    def _raw_pages(self, layout: bool, hyphens: str = "space") -> list[str]:
        key = (layout, hyphens)
        if key not in self._raw_cache:
            if hyphens != "space":
                space = self._raw_pages(layout)
                self._raw_cache[key] = [
                    normalise(_join_word_tokens([(w, w.text) for w in page], hyphens))
                    if self._ends_in_hyphen(page)
                    else text
                    for page, text in zip(self._words(layout), space)
                ]
            else:
                self._raw_cache[key] = [
                    normalise(_join_word_tokens([(w, w.text) for w in page]))
                    for page in self._words(layout)
                ]
        return self._raw_cache[key]

    def _filter_pages(self, layout: bool) -> list[str]:
        """Page texts for _candidate_windows: a word split across a line is in the text with
        the hyphen removed, but only in pieces in the text left alone, so both are there."""
        return [
            a if a == b else a + " " + b
            for a, b in zip(self._raw_pages(layout), self._raw_pages(layout, "drop"))
        ]

    @staticmethod
    def _candidate_windows(parts: list[str], raw_pages: list[str]) -> tuple[list[int], list[tuple[int, int]]]:
        tokens = [tok for p in parts for tok in re.findall(r"[A-Za-z0-9]+", p)]
        singles: list[int] = []
        pairs: list[tuple[int, int]] = []
        for idx, raw in enumerate(raw_pages):
            if all(tok in raw for tok in tokens):
                singles.append(idx)
        for idx in range(len(raw_pages) - 1):
            if idx in singles or (idx + 1) in singles:
                continue
            combined = raw_pages[idx] + " " + raw_pages[idx + 1]
            if all(tok in combined for tok in tokens):
                pairs.append((idx, idx + 1))
        return singles, pairs

    def contains(self, parts: list[str]) -> bool:
        for layout in (True, False):
            singles, pairs = self._candidate_windows(parts, self._filter_pages(layout))
            for idx in singles:
                texts = [self._clean_page(idx, layout, h) for h in self.HYPHENS]
                if found_in(parts, list(dict.fromkeys(texts))):
                    return True
            for i1, i2 in pairs:
                texts = [
                    self._clean_page(i1, layout, h) + " " + self._clean_page(i2, layout, h)
                    for h in self.HYPHENS
                ]
                if found_in(parts, list(dict.fromkeys(texts))):
                    return True
        return False

    def match_in_raw(self, parts: list[str]) -> int | None:
        """Return 1-based page number if `parts` matches raw uncleaned PDF text, else None."""
        for layout in (True, False):
            singles, pairs = self._candidate_windows(parts, self._filter_pages(layout))
            for idx in singles:
                texts = [self._raw_pages(layout, h)[idx] for h in self.HYPHENS]
                if found_in(parts, list(dict.fromkeys(texts))):
                    return idx + 1
            for i1, i2 in pairs:
                texts = [
                    self._raw_pages(layout, h)[i1] + " " + self._raw_pages(layout, h)[i2]
                    for h in self.HYPHENS
                ]
                if found_in(parts, list(dict.fromkeys(texts))):
                    return i1 + 1
        return None


def _pdf_texts_clean(path: Path) -> list[str]:
    """Cleaned text of a PDF (struck-through words removed), with and without layout."""
    layout_pages = extract_pdf_word_pages(path, layout=True)
    nolayout_pages = extract_pdf_word_pages(path, layout=False)
    n_pages = len(layout_pages)
    if n_pages == 0:
        return ["", ""]

    def geom(idx: int) -> tuple[list[HBar], list[tuple[float, float]]]:
        return extract_svg_page_geometry(path, idx + 1)

    if n_pages > 1:
        with concurrent.futures.ThreadPoolExecutor(max_workers=min(8, n_pages)) as pool:
            geoms = list(pool.map(geom, range(n_pages)))
    else:
        geoms = [geom(0)]

    out_layout: list[str] = []
    out_nolayout: list[str] = []
    for idx in range(n_pages):
        bars, glyphs = geoms[idx]
        c_lay, _, _ = clean_pdf_page(layout_pages[idx], bars, glyphs)
        out_layout.append(c_lay)
        nl_words = nolayout_pages[idx] if idx < len(nolayout_pages) else []
        c_nolay, _, _ = clean_pdf_page(nl_words, bars, glyphs)
        out_nolayout.append(c_nolay)
    return [" ".join(t for t in out_layout if t), " ".join(t for t in out_nolayout if t)]


def pdf_texts(path: Path) -> list[str]:
    """The cleaned text of a PDF (struck-through words removed), with and without -layout."""
    return _pdf_texts_clean(path)


_DEFAULT_PDF_TEXTS = pdf_texts


def dump_pdf_redlines(path: Path, page_nums: list[int] | None = None) -> list[PageRedline]:
    """Extract clean, raw, and redline-annotated (~~deleted~~ / ++inserted++) text per page."""
    layout_pages = extract_pdf_word_pages(path, layout=True)
    total = len(layout_pages)
    if page_nums is None:
        selected = list(range(1, total + 1))
    else:
        for pno in page_nums:
            if pno < 1 or pno > total:
                raise ValueError(f"page {pno} out of range (1..{total}) for {path}")
        selected = page_nums
    results: list[PageRedline] = []
    for pno in selected:
        words = layout_pages[pno - 1]
        bars, glyphs = extract_svg_page_geometry(path, pno)
        clean, redline, struck = clean_pdf_page(words, bars, glyphs)
        raw = normalise(_join_word_tokens([(w, w.text) for w in words]))
        results.append(PageRedline(pno, clean, raw, redline, struck))
    return results


def source_texts(path: Path) -> list[str]:
    """The normalised texts a source can be quoted from (with struck-through text removed)."""
    if path.suffix.lower() == ".pdf":
        return [normalise(text) for text in pdf_texts(path)]
    return [normalise(page_text(path.read_bytes(), drop_struck=True))]


def undated(text: str) -> str:
    """Normalised page text without the day's date in legislation.gov.uk's status line, so
    that a page fetched on another day is not taken for a changed provision."""
    return STATUS_LINE_DATE.sub(r"\1", text)


def source_hash(path: Path, hash_of: str) -> str:
    """The SHA-256 of a source's bytes, or of its normalised text. For a web page that is the
    text of its own content, so that a new menu or footer is not taken for a change, and
    without the date in the status line (see undated)."""
    raw = path.read_bytes()
    if hash_of == "text":
        read = content_text if path.suffix.lower() in (".html", ".htm") else page_text
        return hashlib.sha256(undated(normalise(read(raw))).encode("utf-8")).hexdigest()
    return hashlib.sha256(raw).hexdigest()


def default_hash_of(name: str) -> str:
    return "file" if name.lower().endswith(".pdf") else "text"


@dataclasses.dataclass
class Quotation:
    """A passage between double quotation marks in one of the rule's files."""

    file: str
    line: int
    text: str


def readme_blocks(text: str) -> list[tuple[str, int]]:
    """Paragraphs outside code fences, with the number of each one's first line.

    Inline code spans and HTML tags are not quoted from, so they go.
    """
    blocks: list[tuple[str, int]] = []
    block: list[str] = []
    start = 0
    fence = False

    def flush() -> None:
        if block:
            cleaned = re.sub(r"`[^`]*`", " ", "\n".join(block))
            cleaned = re.sub(r"<[^>]*>", " ", cleaned)
            blocks.append((cleaned, start))
        block.clear()

    for number, line in enumerate(text.splitlines(), 1):
        if fence:
            fence = not line.lstrip().startswith("```")
            continue
        if line.lstrip().startswith("```"):
            flush()
            fence = True
        elif not line.strip():
            flush()
        else:
            if not block:
                start = number
            block.append(line)
    flush()
    return blocks


def json_strings(value: object) -> list[str]:
    """Every string value in parsed JSON, at any depth; keys are not values."""
    if isinstance(value, str):
        return [value]
    if isinstance(value, dict):
        return [text for item in value.values() for text in json_strings(item)]
    if isinstance(value, list):
        return [text for item in value for text in json_strings(item)]
    return []


def json_blocks(raw: str, strings: list[str]) -> list[tuple[str, int]]:
    """Each string as one block, with its line where the raw file shows it."""
    blocks = []
    for text in strings:
        escaped = json.dumps(text, ensure_ascii=False)[1:-1]
        index = raw.find(escaped[:30]) if escaped else -1
        line = raw[:index].count("\n") + 1 if index >= 0 else 0
        blocks.append((text, line))
    return blocks


def bend_blocks(text: str) -> list[tuple[str, int]]:
    """Runs of # comment lines joined into one block, with the first line's number."""
    blocks: list[tuple[str, int]] = []
    block: list[str] = []
    start = 0
    for number, line in enumerate(text.splitlines(), 1):
        stripped = line.lstrip()
        if not stripped.startswith("#"):
            if block:
                blocks.append(("\n".join(block), start))
            block = []
            continue
        if not block:
            start = number
        comment = stripped[1:]
        block.append(comment[1:] if comment.startswith(" ") else comment)
    if block:
        blocks.append(("\n".join(block), start))
    return blocks


def add_quotations(
    name: str, blocks: list[tuple[str, int]], quotations: list[Quotation], problems: list[str]
) -> None:
    for text, start in blocks:
        text = text.translate(str.maketrans(FIXED_MARKS))
        marks = [i for i, mark in enumerate(text) if mark == '"']
        if len(marks) % 2:
            odd = marks[-1]
            problems.append(
                f"unbalanced quotation marks  {name}:{start + text[:odd].count(chr(10))}"
            )
        for first, second in zip(marks[0::2], marks[1::2]):
            line = start + text[:first].count("\n")
            quotations.append(Quotation(name, line, text[first + 1 : second]))


def figure_quotations(rule: Path, problems: list[str]) -> list[Quotation]:
    """Every "quote" in figures.json is a passage of the source, whole, with no marks round it."""
    path = rule / "figures.json"
    if not path.is_file():
        return []
    raw = path.read_text()
    try:
        record = json.loads(raw)
        quotes = [entry.get("quote", []) for entry in record["entries"]]
    except (ValueError, KeyError, TypeError, AttributeError) as error:
        problems.append(f"could not read figures.json: {error}")
        return []
    strings = [text for quote in quotes for text in json_strings(quote)]
    return [Quotation("figures.json", line, text) for text, line in json_blocks(raw, list(dict.fromkeys(strings)))]


class _HtmlQuotations(HTMLParser):
    """Extract `<q>` elements and double-quoted prose passages from an HTML file."""

    def __init__(self, name: str) -> None:
        super().__init__(convert_charrefs=True)
        self.name = name
        self.skip_stack: list[tuple[str, bool]] = []
        self.skip_count = 0
        self.q_depth = 0
        self.q_parts: list[str] = []
        self.q_line = 0
        self.text_parts: list[str] = []
        self.text_line = 1
        self.quotations: list[Quotation] = []
        self.problems: list[str] = []

    def _flush_text(self) -> None:
        if self.text_parts:
            add_quotations(
                self.name, [("".join(self.text_parts), self.text_line)], self.quotations, self.problems
            )
            self.text_parts.clear()

    def handle_starttag(self, tag: str, attrs: list) -> None:
        attrs_dict = dict(attrs)
        if tag not in VOID_TAGS:
            skipped = tag in DROPPED_TAGS or tag in STRUCK_TAGS or bool(
                LINE_THROUGH_RE.search(attrs_dict.get("style") or "")
            )
            self.skip_stack.append((tag, skipped))
            if skipped:
                self.skip_count += 1
        if self.skip_count:
            return
        if tag == "q":
            self._flush_text()
            if self.q_depth == 0:
                self.q_line = self.getpos()[0]
                self.q_parts.clear()
            self.q_depth += 1
        elif tag in ("p", "li", "td", "th", "h1", "h2", "h3", "h4", "h5", "h6", "div", "blockquote"):
            self._flush_text()
            self.text_line = self.getpos()[0]
        elif self.q_depth:
            self.q_parts.append(" ")
        else:
            if not self.text_parts:
                self.text_line = self.getpos()[0]
            self.text_parts.append(" ")

    def handle_endtag(self, tag: str) -> None:
        was_skipped = self.skip_count > 0
        if tag not in VOID_TAGS:
            for idx in range(len(self.skip_stack) - 1, -1, -1):
                if self.skip_stack[idx][0] == tag:
                    for _, s in self.skip_stack[idx:]:
                        if s:
                            self.skip_count -= 1
                    del self.skip_stack[idx:]
                    break
        if was_skipped:
            return
        if tag == "q" and self.q_depth:
            self.q_depth -= 1
            if self.q_depth == 0:
                q_text = "".join(self.q_parts).strip()
                if q_text:
                    self.quotations.append(Quotation(self.name, self.q_line, q_text))
                self.q_parts.clear()
                self.text_line = self.getpos()[0]
        elif tag in ("p", "li", "td", "th", "h1", "h2", "h3", "h4", "h5", "h6", "div", "blockquote"):
            self._flush_text()
        elif self.q_depth:
            self.q_parts.append(" ")
        else:
            self.text_parts.append(" ")

    def handle_data(self, data: str) -> None:
        if self.skip_count:
            return
        if self.q_depth:
            self.q_parts.append(data)
        else:
            if not self.text_parts:
                self.text_line = self.getpos()[0]
            self.text_parts.append(data)

    def close(self) -> None:
        super().close()
        self._flush_text()


def quotations_in_file(path: Path) -> tuple[list[Quotation], list[str]]:
    """Extract quotations from a standalone file (`.html`, `.md`, `.txt`, `.json`, `.bend`)."""
    quotations: list[Quotation] = []
    problems: list[str] = []
    name = path.name
    suffix = path.suffix.lower()
    raw = path.read_text(encoding="utf-8")
    if suffix in (".html", ".htm"):
        parser = _HtmlQuotations(name)
        parser.feed(raw)
        parser.close()
        return parser.quotations, parser.problems
    if suffix == ".json":
        try:
            value = json.loads(raw)
        except ValueError as error:
            return [], [f"could not read {name}: {error}"]
        add_quotations(name, json_blocks(raw, json_strings(value)), quotations, problems)
        return quotations, problems
    if suffix == ".bend":
        add_quotations(name, bend_blocks(raw), quotations, problems)
        return quotations, problems
    add_quotations(name, readme_blocks(raw), quotations, problems)
    return quotations, problems


def quotations_in(rule: Path) -> tuple[list[Quotation], list[str]]:
    """The quotations in the rule's files, and the problems met reading them."""
    quotations: list[Quotation] = []
    problems: list[str] = []
    readme = rule / "README.md"
    if readme.is_file():
        add_quotations("README.md", readme_blocks(readme.read_text()), quotations, problems)
    for name in ("rule.json", "examples.json"):
        path = rule / name
        if not path.is_file():
            continue
        raw = path.read_text()
        try:
            value = json.loads(raw)
        except ValueError as error:
            problems.append(f"could not read {name}: {error}")
            continue
        add_quotations(name, json_blocks(raw, json_strings(value)), quotations, problems)
    quotations += figure_quotations(rule, problems)
    for path in sorted(rule.glob("*.bend")):
        add_quotations(path.name, bend_blocks(path.read_text()), quotations, problems)
    return quotations, problems


def follow(parts: list[str], text: str, start: int) -> bool:
    """Whether the parts come next in the text, in order, each beginning no more than
    MOST_LEFT_OUT characters after the end of the one before it."""
    if not parts:
        return True
    part, limit = parts[0], start + MOST_LEFT_OUT + len(parts[0])
    position = text.find(part, start, limit)
    while position >= 0:
        if follow(parts[1:], text, position + len(part)):
            return True
        position = text.find(part, position + 1, limit)
    return False


def find(parts: list[str], texts: list[str]) -> bool:
    """Whether one text holds every part, in order, with no more left out between two parts
    than an ellipsis may stand for."""
    for text in texts:
        position = text.find(parts[0])
        while position >= 0:
            if follow(parts[1:], text, position + len(parts[0])):
                return True
            position = text.find(parts[0], position + 1)
    return False


def parts_of(quotation: str) -> list[str]:
    """A quotation split where the writer left out words with an ellipsis."""
    return [part for part in ELLIPSIS.split(quotation) if part]


def found_in(parts: list[str], texts: list[str]) -> bool:
    """Whether the parts are in one text; a trailing full stop or comma is forgiven."""
    if find(parts, texts):
        return True
    if parts[-1][-1:] in (".", ","):
        return find(parts[:-1] + [parts[-1][:-1]], texts)
    return False


def load_record(rule: Path) -> dict:
    """sources.json, checked: every source needs a bare file name and a url."""
    path = rule / "sources.json"
    try:
        record = json.loads(path.read_text())
    except (OSError, ValueError) as error:
        raise ValueError(f"cannot read {path}: {error}") from error
    sources = record.get("sources") if isinstance(record, dict) else None
    if not isinstance(sources, list):
        raise ValueError(f"{path} needs a 'sources' list")
    for entry in sources:
        ok = isinstance(entry, dict) and isinstance(entry.get("file"), str)
        if not ok or not isinstance(entry.get("url"), str):
            raise ValueError(f"{path}: every source needs a 'file' and a 'url'")
        if not entry["url"].startswith(("https://", "http://")):
            raise ValueError(f"{path}: 'url' must be a web address, not {entry['url']!r}")
        name = entry["file"]
        if name != Path(name).name or name.startswith("."):
            raise ValueError(f"{path}: 'file' must be a bare file name, not {name!r}")
        if entry.get("hash_of") not in (None, "file", "text"):
            raise ValueError(f"{path}: 'hash_of' must be 'file' or 'text'")
    listed = record.get("not_quotations", [])
    if not isinstance(listed, list) or not all(isinstance(text, str) for text in listed):
        raise ValueError(f"{path}: 'not_quotations' must be a list of strings")
    return record


def rule_urls_of(rule: Path) -> list[str]:
    """The urls the rule names as its sources."""
    path = rule / "rule.json"
    try:
        listed = json.loads(path.read_text())["sources"]
        return [entry["url"] for entry in listed]
    except (OSError, ValueError, KeyError, TypeError) as error:
        raise ValueError(f"cannot read {path}: {error}") from error


def url_problems(rule_urls: list[str], sources: list[dict]) -> list[str]:
    """Every url in rule.json must have exactly one entry in the record, and no more."""
    problems = []
    counted = Counter(entry["url"] for entry in sources)
    for url, count in counted.items():
        if count > 1:
            problems.append(f"{count} entries in sources.json for one url: {url}")
        if url not in rule_urls:
            problems.append(f"in sources.json but not in rule.json: {url}")
    for url in rule_urls:
        if counted[url] != 1:
            problems.append(f"in rule.json but not once in sources.json: {url}")
    return problems


def read_url(url: str) -> bytes:
    """The bytes at the url. Publishers filter on the name a program gives, and they do not
    filter alike: one refuses this checker's name and accepts Python's own, another the
    reverse. So a request refused with 403 is made once more under Python's own name."""
    try:
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=60) as response:
            return response.read(LARGEST_SOURCE + 1)
    except urllib.error.HTTPError as error:
        if error.code != 403:
            raise
    with urllib.request.urlopen(urllib.request.Request(url), timeout=60) as response:
        return response.read(LARGEST_SOURCE + 1)


def fetch(sources: list[dict], folder: Path) -> list[tuple[dict, str, bool]]:
    """Fetch each url into the folder. Returns the sources that could not be fetched, each
    with what went wrong and whether its address no longer answers at all (404 or 410),
    which is a sign the source has moved and not that this machine was refused."""
    failures: list[tuple[dict, str, bool]] = []
    for entry in sources:
        try:
            content = read_url(entry["url"])
            if len(content) > LARGEST_SOURCE:
                raise ValueError(f"more than {LARGEST_SOURCE} bytes")
            (folder / entry["file"]).write_bytes(content)
        except Exception as error:  # a failed download must not stop the others
            gone = isinstance(error, urllib.error.HTTPError) and error.code in (404, 410)
            failures.append((entry, str(error), gone))
    return failures


def download(sources: list[dict], folder: Path) -> tuple[list[str], set[str]]:
    """Fetch each url into the folder; returns the problems and the files that failed."""
    failures = fetch(sources, folder)
    problems = [
        f"could not download {entry['url']}: {error}. Save it by hand as "
        f"{entry['file']} in a folder with the other sources and use --sources"
        for entry, error, _ in failures
    ]
    return problems, {entry["file"] for entry, _, _ in failures}


def record_hashes(sources: list[dict], folder: Path, today: str) -> None:
    """Set the hash of every source found in the folder, and read_on where it moved."""
    for entry in sources:
        path = folder / entry["file"]
        if not path.is_file():
            continue
        hash_of = entry.get("hash_of") or default_hash_of(entry["file"])
        digest = source_hash(path, hash_of)
        entry["hash_of"] = hash_of
        if entry.get("sha256") != digest:
            entry["read_on"] = today
        entry["sha256"] = digest


def _parse_page_spec(spec: str) -> list[int]:
    """Parse `--pages` like `'33'`, `'71-72'`, `'1,5-7'` into sorted unique 1-based page numbers."""
    pages: list[int] = []
    seen: set[int] = set()
    for part in spec.split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            lo_s, hi_s = part.split("-", 1)
            lo, hi = int(lo_s.strip()), int(hi_s.strip())
            if lo < 1 or hi < lo:
                raise ValueError(f"invalid page range {part!r}")
            for pno in range(lo, hi + 1):
                if pno not in seen:
                    seen.add(pno)
                    pages.append(pno)
        else:
            pno = int(part)
            if pno < 1:
                raise ValueError(f"invalid page number {pno}")
            if pno not in seen:
                seen.add(pno)
                pages.append(pno)
    if not pages:
        raise ValueError("empty --pages specification")
    return pages


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument(
        "rule_dir", nargs="*", help="a rule folder, for example rules/app_scam_reimbursement"
    )
    parser.add_argument("--sources", type=Path, help="a folder holding the source files")
    parser.add_argument(
        "--record", action="store_true", help="write the hashes and today's date into sources.json"
    )
    parser.add_argument("--verbose", action="store_true", help="show every quotation that is found")
    parser.add_argument(
        "--watch",
        type=Path,
        metavar="REPORT",
        help="check every rule that has a sources.json (or the ones named) and write a report",
    )
    parser.add_argument(
        "--dump-redline",
        type=Path,
        metavar="PDF",
        help="print page text with ~~deleted~~ and ++inserted++ markers for a PDF",
    )
    parser.add_argument(
        "--pages",
        type=str,
        help="optional page range for --dump-redline (for example 71-72 or 33)",
    )
    parser.add_argument(
        "--check-file",
        type=Path,
        nargs="+",
        metavar="FILE",
        help="check quoted passages in FILE(s) against RULE_DIR/sources.json",
    )
    args = parser.parse_args(argv)

    if args.dump_redline is not None:
        if args.rule_dir or args.watch or args.sources or args.record or args.check_file:
            parser.error("--dump-redline takes only a PDF path and optional --pages")
        if not args.dump_redline.is_file():
            print(f"No such PDF file: {args.dump_redline}")
            return 2
        try:
            page_nums = _parse_page_spec(args.pages) if args.pages else None
            pages = dump_pdf_redlines(args.dump_redline, page_nums)
        except MissingTool as error:
            print(error)
            return 2
        except ValueError as error:
            print(error)
            return 2
        for page in pages:
            print(f"=== Page {page.page_num} ===")
            print(page.redline_text)
        return 0

    if args.pages is not None:
        parser.error("--pages requires --dump-redline")

    if args.watch is not None:
        if args.sources is not None or args.record or args.check_file is not None:
            parser.error("--watch downloads the sources itself and records nothing")
        return watch([Path(name) for name in args.rule_dir] or rules_with_a_record(), args.watch)
    if len(args.rule_dir) != 1:
        parser.error("name one rule folder")
    rule = Path(args.rule_dir[0])
    if not rule.is_dir():
        print(f"No such rule folder: {rule}")
        return 2
    if args.check_file is not None:
        if args.record:
            parser.error("--check-file cannot be combined with --record")
        for target in args.check_file:
            if not target.is_file():
                print(f"No such file: {target}")
                return 2
    try:
        record = load_record(rule)
        rule_urls = rule_urls_of(rule)
    except ValueError as error:
        print(error)
        return 2
    sources = record["sources"]
    problems = url_problems(rule_urls, sources)

    if args.sources is not None:
        return check(
            rule,
            record,
            sources,
            args.sources,
            set(),
            problems,
            args.record,
            args.verbose,
            check_files=args.check_file,
        )
    with tempfile.TemporaryDirectory() as scratch:
        download_problems, failed = download(sources, Path(scratch))
        problems += download_problems
        return check(
            rule,
            record,
            sources,
            Path(scratch),
            failed,
            problems,
            args.record,
            args.verbose,
            check_files=args.check_file,
        )


def unreadable(
    name: str,
    error: Exception,
    problems: list[str],
    notes: list[tuple[str, str]],
    lines: list[str] | None = None,
) -> None:
    """Say, in one line, that a source could not be read, and why: in `lines` to be printed
    with the rest, or at once."""
    reason = (str(error).strip().splitlines() or [type(error).__name__])[0]
    line = f"could not read {name}: {reason}"
    if lines is None:
        print(line)
    else:
        lines.append(line)
    problems.append(line)
    notes.append(("record", line))


def check(
    rule: Path,
    record: dict,
    sources: list[dict],
    folder: Path,
    failed: set[str],
    problems: list[str],
    record_now: bool,
    verbose: bool,
    notes: list[tuple[str, str]] | None = None,
    check_files: list[Path] | None = None,
) -> int:
    """The whole check against the files in the folder. Prints a line per source, a line
    per problem quotation, and the summary. Returns the exit code. Each thing found here is
    also added to `notes`, where a list is given, as its kind ("changed", "not found" or
    "record") and its line.
    """
    if notes is None:
        notes = []
    for problem in problems:
        print(problem)
    if record_now:
        record_hashes(sources, folder, datetime.date.today().isoformat())
        (rule / "sources.json").write_text(json.dumps(record, indent=2, ensure_ascii=False) + "\n")

    texts: dict[str, list[str]] = {}
    pdf_corpora: dict[str, PdfCorpus] = {}
    raw_html_texts: dict[str, list[str]] = {}
    use_pdf_corpus = pdf_texts is _DEFAULT_PDF_TEXTS
    lines: list[str] = []
    unchanged = 0

    def lazily(name: str, corpus: PdfCorpus, method: Callable, parts: list[str]):
        """What a method of the corpus says, or None, once the file is found unreadable."""
        try:
            return method(corpus, parts)
        except MissingTool:
            raise
        except (ValueError, ET.ParseError) as error:
            pdf_corpora.pop(name, None)
            unreadable(name, error, problems, notes)
            return None

    for entry in sources:
        name = entry["file"]
        if name in failed:
            continue
        path = folder / name
        if not path.is_file():
            lines.append(f"not in the sources folder: {name}")
            problems.append(f"not in the sources folder: {name}")
            notes.append(("record", lines[-1]))
            continue
        digest = source_hash(path, entry.get("hash_of") or default_hash_of(name))
        recorded = entry.get("sha256")
        if recorded is None:
            lines.append(f"no hash recorded: run with --record  {name}")
            problems.append(f"no hash recorded: run with --record  {name}")
            notes.append(("record", lines[-1]))
        elif recorded == digest:
            unchanged += 1
            lines.append(f"ok       {name}  (read {entry.get('read_on', '?')})")
        else:
            lines.append(f"CHANGED since it was read on {entry.get('read_on', '?')}: {name}")
            problems.append(f"CHANGED since it was read on {entry.get('read_on', '?')}: {name}")
            notes.append(("changed", lines[-1]))
        try:
            if path.suffix.lower() == ".pdf" and use_pdf_corpus:
                pdf_corpora[name] = PdfCorpus(path)
            else:
                texts[name] = source_texts(path)
                if path.suffix.lower() != ".pdf":
                    raw_html_texts[name] = [
                        normalise(page_text(path.read_bytes(), drop_struck=False))
                    ]
        except MissingTool as error:
            print(error)
            return 2
        except (ValueError, ET.ParseError) as error:
            unreadable(name, error, problems, notes, lines)
    for line in lines:
        print(line)

    try:
        if check_files is not None:
            quotations: list[Quotation] = []
            scan_problems: list[str] = []
            for target in check_files:
                q_list, p_list = quotations_in_file(target)
                quotations.extend(q_list)
                scan_problems.extend(p_list)
        else:
            quotations, scan_problems = quotations_in(rule)
    except Exception as error:  # a file that cannot be read should not stop the report
        print(f"could not read the rule's files: {error}")
        return 1
    for problem in scan_problems:
        print(problem)
    problems += scan_problems
    notes += [("record", problem) for problem in scan_problems]

    not_quotations = {normalise(text) for text in record.get("not_quotations", [])}
    found = missing = skipped = 0
    for quotation in quotations:
        quote = normalise(quotation.text)
        if quote in not_quotations:
            skipped += 1
            continue
        parts = parts_of(quote)
        if not parts:
            missing += 1
            print(f"empty quotation  {quotation.file}:{quotation.line}")
            problems.append(f"empty quotation  {quotation.file}:{quotation.line}")
            notes.append(("record", problems[-1]))
            continue
        where = next((name for name, text in texts.items() if found_in(parts, text)), None)
        if where is None:
            where = next(
                (
                    name
                    for name, corpus in list(pdf_corpora.items())
                    if lazily(name, corpus, PdfCorpus.contains, parts)
                ),
                None,
            )
        if where is None:
            missing += 1
            struck_hit: tuple[str, int | None] | None = None
            for name, corpus in list(pdf_corpora.items()):
                pno = lazily(name, corpus, PdfCorpus.match_in_raw, parts)
                if pno is not None:
                    struck_hit = (name, pno)
                    break
            if struck_hit is None:
                for name, raw_text in raw_html_texts.items():
                    if found_in(parts, raw_text):
                        struck_hit = (name, None)
                        break
            if struck_hit is not None:
                src_name, pno = struck_hit
                loc = f"{src_name}, p. {pno}" if pno is not None else src_name
                msg = (
                    f"quotation includes struck-through (deleted) text  "
                    f'{quotation.file}:{quotation.line}  "{quote}"  (in {loc})'
                )
            else:
                msg = f'not found in the sources read  {quotation.file}:{quotation.line}  "{quote}"'
            print(msg)
            problems.append(msg.split('  "', 1)[0])
            notes.append(("not found", msg))
        else:
            found += 1
            if verbose:
                print(f'{quotation.file}:{quotation.line}  found in {where}  "{quote[:70]}"')
    if check_files is None:
        for text in record.get("not_quotations", []):
            if normalise(text) not in {normalise(q.text) for q in quotations}:
                print(f'listed as not a quotation but not used: "{text}"')
                problems.append("listed as not a quotation but not used")
                notes.append(("record", f'listed as not a quotation but not used: "{text}"'))
    print("")

    print(
        f"{len(quotations)} quotations: {found} found, {missing} not found; "
        f"{skipped} passages listed as not quotations; "
        f"{len(sources)} sources, {unchanged} unchanged"
    )
    loaded_sources = len(texts) + len(pdf_corpora)
    if loaded_sources < len(sources):
        print(
            f"{len(sources) - loaded_sources} of the sources could not be read, so a quotation "
            "from one of them shows as not found."
        )
    return 1 if problems else 0


# ---- the weekly watch ----------------------------------------------------------------------


def rules_with_a_record() -> list[Path]:
    """Every rule folder beside this script that has a sources.json."""
    rules = Path(__file__).resolve().parent / "rules"
    return sorted(path.parent for path in rules.glob("*/sources.json"))


def plain(text: str) -> str:
    """One line of the report: what a server said is shown as text and cannot close the block
    it is shown in or call on anyone."""
    return " ".join(text.replace("`", "'").replace("@", "(at)").split())[:500]


def watch_one(rule: Path) -> tuple[list[str], list[str]] | None:
    """Fetch one rule's sources and check it. Returns what needs a person and what could
    not be fetched, as lines; None if the check could not run on this machine."""
    try:
        record = load_record(rule)
        rule_urls = rule_urls_of(rule)
    except ValueError as error:
        print(error)
        return [str(error)], []
    sources = record["sources"]
    person = url_problems(rule_urls, sources)
    refused: list[str] = []
    notes: list[tuple[str, str]] = []
    with tempfile.TemporaryDirectory() as scratch:
        failures = fetch(sources, Path(scratch))
        shown = [f"could not download {entry['url']}: {error}" for entry, error, _ in failures]
        failed = {entry["file"] for entry, _, _ in failures}
        code = check(rule, record, sources, Path(scratch), failed, person + shown, False, False, notes)
    if code == 2:
        return None
    for entry, error, gone in failures:
        if gone:
            person.append(f"no longer at its address ({error}): {entry['url']}")
        else:
            refused.append(f"{entry['url']} ({error})")
    person += [line for kind, line in notes if kind != "not found"]
    missing = [line for kind, line in notes if kind == "not found"]
    if not failures:
        person += missing
    elif missing:
        # With a source unread, a quotation that is not found may simply be from that source.
        count = "1 quotation was" if len(missing) == 1 else f"{len(missing)} quotations were"
        they = "It may be from a source that was not fetched, so it was" if len(missing) == 1 else (
            "They may be from a source that was not fetched, so they were")
        (refused if refused else person).append(
            f"{count} not found in the sources that were read. {they} not checked this time"
        )
    return person, refused


def watch(rules: list[Path], report: Path) -> int:
    """Fetch and check each rule, and write the report. See the top of this file."""
    needs: dict[str, list[str]] = {}
    unread: dict[str, list[str]] = {}
    for rule in rules:
        name = f"rules/{rule.name}"
        print(f"== {name}")
        if not rule.is_dir():
            print(f"No such rule folder: {rule}")
            return 2
        found = watch_one(rule)
        if found is None:
            return 2
        person, refused = found
        if person:
            needs[name] = person
        if refused:
            unread[name] = refused
        print("")

    fence = "`" * 3
    text = [
        "Each source named in a rule's `sources.json` was fetched again and every quotation "
        "on the rule's page was looked for in it, word for word "
        "(`python3 check_quotations.py --watch`).",
        "",
    ]
    for name, lines in needs.items():
        text += [f"### {name}: needs a person", "", f"{fence}text", *map(plain, lines), fence, ""]
    if needs:
        text += [
            "What to do: read the source again beside the rule's page. If the rule still reads "
            "it correctly, put the page's quotations right where the wording moved and record "
            "the source again with `python3 check_quotations.py rules/<rule> --record`. If the "
            "source now says something else, the rule needs changing, or a new rule beside it "
            "(see \"When a source changes\" in `CONTRIBUTING.md`).",
            "",
        ]
    if unread:
        text += [
            "### Could not be fetched this time (not a change)",
            "",
            "These sources did not answer this run, so they were not checked. Some publishers "
            "refuse requests from GitHub's machines. To check one, run "
            "`python3 check_quotations.py rules/<rule>` on another machine.",
            "",
            f"{fence}text",
            *(plain(f"{name}: {line}") for name, lines in unread.items() for line in lines),
            fence,
            "",
        ]
    if not needs and not unread:
        text += [
            f"Nothing to report: every source of the {len(rules)} rules checked is unchanged "
            "and every quotation was found.",
            "",
        ]
    report.write_text("\n".join(text))
    print(f"report written to {report}")
    return 1 if needs else 3 if unread else 0


if __name__ == "__main__":
    sys.exit(main())
