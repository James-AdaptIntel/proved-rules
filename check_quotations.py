#!/usr/bin/env python3
"""Check the quoted passages in a rule against the sources they quote.

    python3 check_quotations.py RULE_DIR --sources DIR     check against files already in DIR
    python3 check_quotations.py RULE_DIR                   download each source, then check
    python3 check_quotations.py RULE_DIR --sources DIR --record
                                                           also write the hashes and today's
                                                           date into RULE_DIR/sources.json

Every passage in double quotation marks in the rule's files is a quotation from one of the
rule's sources, named in RULE_DIR/sources.json. Each one must be found, word for word, in a
source, and each source must still be the file that was read. Exit 0 when every quotation is
found and no source has changed; 1 otherwise; 2 for a usage error or a broken sources.json.
"""

from __future__ import annotations

import argparse
import dataclasses
import datetime
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
import unicodedata
import urllib.request
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path

USER_AGENT = "Mozilla/5.0 (compatible; check_quotations)"
DROPPED_TAGS = ("script", "style", "noscript")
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


class MissingTool(Exception):
    """Raised when a tool the script needs is not installed."""


def normalise(text: str) -> str:
    """One spelling for the many ways a page or a rule writes the same words."""
    text = unicodedata.normalize("NFKC", text)
    for mark, replacement in FIXED_MARKS.items():
        text = text.replace(mark, replacement)
    return re.sub(r"\s+", " ", text).strip()


class _PageText(HTMLParser):
    """Collects the text of a page, keeping a space where each tag was."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []
        self.skipping = 0

    def handle_starttag(self, tag: str, attrs: object) -> None:
        if tag in DROPPED_TAGS:
            self.skipping += 1
        self.parts.append(" ")

    def handle_endtag(self, tag: str) -> None:
        if tag in DROPPED_TAGS and self.skipping:
            self.skipping -= 1
        self.parts.append(" ")

    def handle_data(self, data: str) -> None:
        if not self.skipping:
            self.parts.append(data)


def page_text(raw: bytes) -> str:
    """The text of a web page: tags to spaces, entities unescaped, script and style dropped."""
    parser = _PageText()
    parser.feed(raw.decode("utf-8", errors="replace"))
    parser.close()
    return "".join(parser.parts)


def pdf_texts(path: Path) -> list[str]:
    """The text of a PDF as pdftotext gives it, with and without -layout."""
    if shutil.which("pdftotext") is None:
        raise MissingTool("pdftotext is needed to read PDF sources: brew install poppler")
    texts = []
    for options in (["-layout"], []):
        done = subprocess.run(
            ["pdftotext", *options, str(path), "-"], capture_output=True, check=False
        )
        if done.returncode == 0:
            texts.append(done.stdout.decode("utf-8", errors="replace"))
    return texts


def source_texts(path: Path) -> list[str]:
    """The normalised texts a source can be quoted from."""
    if path.suffix.lower() == ".pdf":
        return [normalise(text) for text in pdf_texts(path)]
    return [normalise(page_text(path.read_bytes()))]


def source_hash(path: Path, hash_of: str) -> str:
    """The SHA-256 of a source's bytes, or of its normalised text for a web page."""
    raw = path.read_bytes()
    if hash_of == "text":
        return hashlib.sha256(normalise(page_text(raw)).encode("utf-8")).hexdigest()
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


def download(sources: list[dict], folder: Path) -> tuple[list[str], set[str]]:
    """Fetch each url into the folder; returns the problems and the files that failed."""
    problems: list[str] = []
    failed: set[str] = set()
    for entry in sources:
        request = urllib.request.Request(entry["url"], headers={"User-Agent": USER_AGENT})
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                content = response.read(LARGEST_SOURCE + 1)
            if len(content) > LARGEST_SOURCE:
                raise ValueError(f"more than {LARGEST_SOURCE} bytes")
            (folder / entry["file"]).write_bytes(content)
        except Exception as error:  # a failed download must not stop the others
            problems.append(
                f"could not download {entry['url']}: {error}. Save it by hand as "
                f"{entry['file']} in a folder with the other sources and use --sources"
            )
            failed.add(entry["file"])
    return problems, failed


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


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("rule_dir", help="a rule folder, for example rules/app_scam_reimbursement")
    parser.add_argument("--sources", type=Path, help="a folder holding the source files")
    parser.add_argument(
        "--record", action="store_true", help="write the hashes and today's date into sources.json"
    )
    parser.add_argument("--verbose", action="store_true", help="show every quotation that is found")
    args = parser.parse_args(argv)

    rule = Path(args.rule_dir)
    if not rule.is_dir():
        print(f"No such rule folder: {rule}")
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
            rule, record, sources, args.sources, set(), problems, args.record, args.verbose
        )
    with tempfile.TemporaryDirectory() as scratch:
        download_problems, failed = download(sources, Path(scratch))
        problems += download_problems
        return check(
            rule, record, sources, Path(scratch), failed, problems, args.record, args.verbose
        )


def check(
    rule: Path,
    record: dict,
    sources: list[dict],
    folder: Path,
    failed: set[str],
    problems: list[str],
    record_now: bool,
    verbose: bool,
) -> int:
    """The whole check against the files in the folder. Prints a line per source, a line
    per problem quotation, and the summary. Returns the exit code.
    """
    for problem in problems:
        print(problem)
    if record_now:
        record_hashes(sources, folder, datetime.date.today().isoformat())
        (rule / "sources.json").write_text(json.dumps(record, indent=2, ensure_ascii=False) + "\n")

    texts: dict[str, list[str]] = {}
    lines: list[str] = []
    unchanged = 0
    for entry in sources:
        name = entry["file"]
        if name in failed:
            continue
        path = folder / name
        if not path.is_file():
            lines.append(f"not in the sources folder: {name}")
            problems.append(f"not in the sources folder: {name}")
            continue
        digest = source_hash(path, entry.get("hash_of") or default_hash_of(name))
        recorded = entry.get("sha256")
        if recorded is None:
            lines.append(f"no hash recorded: run with --record  {name}")
            problems.append(f"no hash recorded: run with --record  {name}")
        elif recorded == digest:
            unchanged += 1
            lines.append(f"ok       {name}  (read {entry.get('read_on', '?')})")
        else:
            lines.append(f"CHANGED since it was read on {entry.get('read_on', '?')}: {name}")
            problems.append(f"CHANGED since it was read on {entry.get('read_on', '?')}: {name}")
        try:
            texts[name] = source_texts(path)
        except MissingTool as error:
            print(error)
            return 2
    for line in lines:
        print(line)

    try:
        quotations, scan_problems = quotations_in(rule)
    except Exception as error:  # a file that cannot be read should not stop the report
        print(f"could not read the rule's files: {error}")
        return 1
    for problem in scan_problems:
        print(problem)
    problems += scan_problems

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
            continue
        where = next((name for name, text in texts.items() if found_in(parts, text)), None)
        if where is None:
            missing += 1
            print(f'not found in the sources read  {quotation.file}:{quotation.line}  "{quote}"')
            problems.append(f"not found in the sources read  {quotation.file}:{quotation.line}")
        else:
            found += 1
            if verbose:
                print(f'{quotation.file}:{quotation.line}  found in {where}  "{quote[:70]}"')
    for text in record.get("not_quotations", []):
        if normalise(text) not in {normalise(q.text) for q in quotations}:
            print(f'listed as not a quotation but not used: "{text}"')
            problems.append("listed as not a quotation but not used")
    print("")

    print(
        f"{len(quotations)} quotations: {found} found, {missing} not found; "
        f"{skipped} passages listed as not quotations; "
        f"{len(sources)} sources, {unchanged} unchanged"
    )
    if len(texts) < len(sources):
        print(
            f"{len(sources) - len(texts)} of the sources could not be read, so a quotation "
            "from one of them shows as not found."
        )
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
