"""Tests for check_quotations.py. Run with: python -m pytest tests/test_check_quotations.py"""

import datetime
import hashlib
import importlib.util
import json
import os
import sys
from pathlib import Path

import pytest

MODULE_PATH = Path(__file__).resolve().parents[1] / "check_quotations.py"
SPEC = importlib.util.spec_from_file_location("check_quotations", MODULE_PATH)
cq = importlib.util.module_from_spec(SPEC)
sys.modules["check_quotations"] = cq
SPEC.loader.exec_module(cq)

URL = "https://example.test/page"
PAGE = """<html><head><style>body { color: red; }</style></head>
<body>
<p>The victim must be reimbursed within five\u2013business days.</p>
<script>var hidden = "not in the text";</script>
<p>Fees &amp; charges apply on request</p>
</body></html>""".encode("utf-8")


def bare_record():
    """A record before the first --record: no hash and no read_on yet."""
    return {"about": "made up for the tests", "sources": [{"file": "page.html", "url": URL}]}


def make_rule(tmp_path, readme="", rule_json=None, examples_json=None, bend=None, record=None):
    """A made-up rule folder with the files the check looks at."""
    rule = tmp_path / "rule"
    rule.mkdir(parents=True)
    (rule / "README.md").write_text(readme)
    if rule_json is None:
        rule_json = {"sources": [{"url": URL}]}
    (rule / "rule.json").write_text(json.dumps(rule_json))
    if examples_json is not None:
        (rule / "examples.json").write_text(json.dumps(examples_json))
    if bend is not None:
        (rule / "MODEL.bend").write_text(bend)
    if record is None:
        record = bare_record()
        record["sources"][0].update(hash_of="text", sha256=page_digest(), read_on=today())
    (rule / "sources.json").write_text(json.dumps(record))
    return rule


def make_sources(tmp_path, page=PAGE):
    folder = tmp_path / "srcs"
    folder.mkdir()
    folder.joinpath("page.html").write_bytes(page)
    return folder


def run(rule, sources, *flags):
    return cq.main([str(rule), "--sources", str(sources), *flags])


def today():
    return datetime.date.today().isoformat()


def page_digest():
    return hashlib.sha256(cq.normalise(cq.page_text(PAGE)).encode("utf-8")).hexdigest()


def test_found_and_not_found(tmp_path, capsys):
    rule = make_rule(
        tmp_path,
        readme=(
            'The rules say "The victim must be reimbursed" plainly.\n'
            "\n"
            'They also say "no such passage anywhere".\n'
        ),
        record=bare_record(),
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert 'not found in the sources read  README.md:3  "no such passage anywhere"' in out
    assert (
        "2 quotations: 1 found, 1 not found; 0 passages listed as not quotations; 1 sources, 0 unchanged"
        in out
    )
    assert "no hash recorded: run with --record  page.html" in out


def test_formatting_does_not_matter(tmp_path, capsys):
    rule = make_rule(
        tmp_path,
        readme=(
            "The page says \u201cmust be\n"
            "reimbursed within five-business\ndays\u201d with curly marks over lines.\n"
            "\n"
            'Wrong case: "Must be reimbursed within five-business days".\n'
        ),
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert "1 found" in out
    assert "not found in the sources read  README.md:5" in out


def test_ellipsis(tmp_path, capsys):
    readme_in_order = 'It reads "The victim must ... business days" with a gap.\n'
    readme_wrong_order = 'It reads "business days ... The victim must" backwards.\n'
    sources = make_sources(tmp_path)
    assert run(make_rule(tmp_path / "a", readme=readme_in_order), sources) == 0
    rule = make_rule(tmp_path / "b", readme=readme_wrong_order)
    assert run(rule, sources) == 1
    assert "not found" in capsys.readouterr().out


def test_ellipsis_does_not_join_passages_far_apart(tmp_path, capsys):
    near = "<p>The victim must be reimbursed" + " and so on" * 50 + " within the limit.</p>"
    far = "<p>The victim must be reimbursed" + " and so on" * 70 + " within the limit.</p>"
    readme = 'It reads "The victim must ... within the limit" with a gap.\n'
    rule = make_rule(tmp_path / "a", readme=readme, record=bare_record())
    assert run(rule, make_sources(tmp_path / "a", near.encode()), "--record") == 0
    rule = make_rule(tmp_path / "b", readme=readme, record=bare_record())
    assert run(rule, make_sources(tmp_path / "b", far.encode()), "--record") == 1
    assert "1 quotations: 0 found, 1 not found" in capsys.readouterr().out


def test_ellipsis_tries_a_later_start(tmp_path, capsys):
    late = " The victim must be paid within the limit.</p>"
    page = "<p>The victim must wait." + " and so on" * 70 + late
    readme = 'It reads "The victim must ... within the limit" with a gap.\n'
    rule = make_rule(tmp_path, readme=readme, record=bare_record())
    assert run(rule, make_sources(tmp_path, page.encode()), "--record") == 0
    assert "1 quotations: 1 found, 0 not found" in capsys.readouterr().out


def test_a_source_must_have_a_web_address(tmp_path, capsys):
    record = bare_record()
    record["sources"][0]["url"] = "file:///etc/hosts"
    rule_json = {"sources": [{"url": "file:///etc/hosts"}]}
    rule = make_rule(tmp_path, rule_json=rule_json, record=record)
    assert run(rule, make_sources(tmp_path)) == 2
    assert "'url' must be a web address" in capsys.readouterr().out


def test_trailing_full_stop_forgiven(tmp_path, capsys):
    rule = make_rule(tmp_path, readme='The page says "Fees & charges apply on request."\n')
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 0
    assert "1 found, 0 not found" in capsys.readouterr().out


def test_readme_code_and_tags_are_not_looked_at(tmp_path, capsys):
    readme = (
        "Text before.\n"
        "\n"
        "```json\n"
        '"inside a fence is not a quotation"\n'
        "```\n"
        "\n"
        'Inline `code with a "quoted" span` is skipped, and a tag\n'
        '<a href="https://example.test/page">link</a> is not quoted either.\n'
        "\n"
        'Real quotation: "The victim must be reimbursed".\n'
    )
    rule = make_rule(tmp_path, readme=readme)
    sources = make_sources(tmp_path)
    assert run(rule, sources, "--verbose") == 0
    out = capsys.readouterr().out
    assert "1 quotations: 1 found, 0 not found" in out
    assert "README.md:10  found in page.html" in out


def test_bend_comments(tmp_path, capsys):
    bend = (
        '# The rules say "The victim must\n'
        '# be reimbursed within five-business days" and more.\n'
        "def f(x: String):\n"
        '  one stray quote in code: " is not looked at\n'
    )
    rule = make_rule(tmp_path, readme='Also "Fees & charges apply on request".\n', bend=bend)
    sources = make_sources(tmp_path)
    assert run(rule, sources, "--verbose") == 0
    out = capsys.readouterr().out
    assert "unbalanced" not in out
    assert "MODEL.bend:1  found in page.html" in out
    assert "2 quotations: 2 found, 0 not found" in out


def test_json_strings_nested(tmp_path, capsys):
    rule_json = {
        "sources": [{"url": URL}],
        "input": {
            "properties": {
                "vulnerable": {"description": 'the page says "The victim must be reimbursed"'}
            }
        },
    }
    examples_json = {"cases": [{"note": 'as written: "Fees & charges apply on request"'}]}
    rule = make_rule(tmp_path, rule_json=rule_json, examples_json=examples_json)
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 0
    assert "2 quotations: 2 found" in capsys.readouterr().out


def test_not_quotations(tmp_path, capsys):
    record = {
        "about": "made up",
        "not_quotations": ["Proved", "banana"],
        "sources": [{"file": "page.html", "url": URL}],
    }
    rule = make_rule(
        tmp_path, readme='The word "Proved" is used in a special sense.\n', record=record
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert 'listed as not a quotation but not used: "banana"' in out
    assert "1 quotations: 0 found, 0 not found; 1 passages listed as not quotations" in out


def test_unbalanced(tmp_path, capsys):
    rule = make_rule(tmp_path, readme='A line with one " quotation mark.\n')
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert "unbalanced quotation marks  README.md:1" in out


def test_record_writes_hashes(tmp_path):
    rule = make_rule(
        tmp_path, readme='It says "The victim must be reimbursed".\n', record=bare_record()
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources, "--record") == 0
    written = json.loads((rule / "sources.json").read_text())
    entry = written["sources"][0]
    assert entry["sha256"] == page_digest()
    assert entry["hash_of"] == "text"
    assert entry["read_on"] == today()
    assert written["about"] == "made up for the tests"


def test_record_is_stable_then_notices_change(tmp_path, capsys):
    rule = make_rule(
        tmp_path, readme='It says "The victim must be reimbursed".\n', record=bare_record()
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources, "--record") == 0
    capsys.readouterr()
    first = (rule / "sources.json").read_bytes()
    assert run(rule, sources, "--record") == 0
    assert (rule / "sources.json").read_bytes() == first
    assert run(rule, sources) == 0
    assert f"ok       page.html  (read {today()})" in capsys.readouterr().out
    sources.joinpath("page.html").write_bytes(PAGE + b"<p>more</p>")
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert f"CHANGED since it was read on {today()}: page.html" in out


def test_record_moves_read_on_only_on_change(tmp_path):
    rule = make_rule(
        tmp_path, readme='It says "The victim must be reimbursed".\n', record=bare_record()
    )
    sources = make_sources(tmp_path)
    assert run(rule, sources, "--record") == 0
    record = json.loads((rule / "sources.json").read_text())
    record["sources"][0]["read_on"] = "2020-01-01"
    (rule / "sources.json").write_text(json.dumps(record, indent=2))
    assert run(rule, sources, "--record") == 0
    assert json.loads((rule / "sources.json").read_text())["sources"][0]["read_on"] == "2020-01-01"
    sources.joinpath("page.html").write_bytes(PAGE + b"<p>more</p>")
    assert run(rule, sources, "--record") == 0
    assert json.loads((rule / "sources.json").read_text())["sources"][0]["read_on"] == today()


def test_url_mismatch(tmp_path, capsys):
    other = "https://example.test/other"
    rule = make_rule(tmp_path, rule_json={"sources": [{"url": other}]})
    sources = make_sources(tmp_path)
    assert run(rule, sources) == 1
    out = capsys.readouterr().out
    assert f"in rule.json but not once in sources.json: {other}" in out
    assert f"in sources.json but not in rule.json: {URL}" in out


def test_missing_source_file(tmp_path, capsys):
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n')
    folder = tmp_path / "srcs"
    folder.mkdir()
    assert run(rule, folder) == 1
    assert "not in the sources folder: page.html" in capsys.readouterr().out


def test_page_text_drops_script_and_style():
    text = cq.page_text(
        b"<style>body { color: red; }</style>"
        b"<p>Fees &amp; charges</p>"
        b'<script>var hidden = "not in the text";</script>'
    )
    assert "Fees & charges" in cq.normalise(text)
    assert "hidden" not in text
    assert "color: red" not in text


def test_page_text_drops_the_tags_inside_a_title():
    # legislation.gov.uk puts marks inside <Title>. A Python that reads <title> as raw text
    # would keep them, and the recorded hash of the file would depend on the Python.
    text = cq.page_text(
        b'<Title><Addition ChangeId="k">Fees</Addition> and <Strong>charges</Strong></Title>'
    )
    assert cq.normalise(text) == "Fees and charges"


# A page laid out as the sources are. FCA, Financial Ombudsman Service and GOV.UK pages use
# <main>; legislation.gov.uk uses <div id="content">; the Payment Systems Regulator puts a
# title block above <main>. In each, {words} and {more} are the page's own.
LAYOUTS = {
    "main": (
        "<header>{menu}</header><main><div><p>{words}</p></div><p>{more}</p></main>"
        "<footer>{footer}</footer>"
    ),
    "content div": (
        '<div id="header">{menu}</div><div id="content"><div><p>{words}</p></div><p>{more}</p></div>'
        '<div id="footer">{footer}</div>'
    ),
    "title banner": (
        '<header>{menu}</header><div class="m-banner__content"><h1>{words}</h1></div>'
        '<main id="main"><p>{more}</p></main><footer>{footer}</footer>'
    ),
}


def laid_out(layout, **changed):
    parts = {
        "menu": "Report a scam",
        "words": "The victim must be reimbursed",
        "more": "Fees apply on request",
        "footer": "All rights reserved",
        **changed,
    }
    return LAYOUTS[layout].format(**parts).encode("utf-8")


@pytest.mark.parametrize("layout", LAYOUTS)
def test_a_new_menu_or_footer_is_not_a_change_but_new_wording_is(tmp_path, capsys, layout):
    # A quotation is looked for in the whole page, so one from the footer is still found.
    readme = 'It says "The victim must be reimbursed", "Fees apply" and "All rights".\n'
    rule = make_rule(tmp_path, readme=readme, record=bare_record())
    sources = make_sources(tmp_path, laid_out(layout))
    assert run(rule, sources, "--record") == 0
    assert "3 quotations: 3 found, 0 not found" in capsys.readouterr().out

    page = sources / "page.html"
    page.write_bytes(laid_out(layout, menu="How to report a scam"))
    assert run(rule, sources) == 0
    assert f"ok       page.html  (read {today()})" in capsys.readouterr().out
    page.write_bytes(laid_out(layout, footer="Every right kept"))
    assert run(rule, sources) == 1  # the footer's quotation has gone; the page has not changed
    out = capsys.readouterr().out
    assert f"ok       page.html  (read {today()})" in out
    assert 'not found in the sources read  README.md:1  "All rights"' in out

    for changed in (
        {"words": "The victim must be reimbursed in part"},
        {"more": "Fees apply on request, from 2027"},
    ):
        page.write_bytes(laid_out(layout, **changed))
        assert run(rule, sources) == 1
        assert f"CHANGED since it was read on {today()}: page.html" in capsys.readouterr().out


def legislation_page(date, words="A transaction report must be made."):
    """A page laid out as legislation.gov.uk lays one out, with its dated status line."""
    return (
        '<html><body><div id="content">'
        "<p>Changes to legislation: Article 26 is up to date with all changes known to be in "
        f"force on or before {date}. There are changes that may be brought into force at a "
        "future date.</p>"
        f"<p>{words}</p>"
        "</div></body></html>"
    ).encode("utf-8")


def test_the_date_in_the_status_line_of_legislation_is_not_a_change_but_new_wording_is(
    tmp_path, capsys
):
    readme = 'It says "A transaction report must be made".\n'
    rule = make_rule(tmp_path, readme=readme, record=bare_record())
    sources = make_sources(tmp_path, legislation_page("12 December 2026"))
    assert run(rule, sources, "--record") == 0
    capsys.readouterr()

    page = sources / "page.html"
    page.write_bytes(legislation_page("14 December 2026"))
    assert run(rule, sources) == 0
    assert f"ok       page.html  (read {today()})" in capsys.readouterr().out

    page.write_bytes(
        legislation_page("14 December 2026", words="A transaction report must be made in a day.")
    )
    assert run(rule, sources) == 1
    assert f"CHANGED since it was read on {today()}: page.html" in capsys.readouterr().out


def test_a_page_with_nothing_in_main_is_hashed_whole():
    assert cq.normalise(cq.content_text(b"<main> </main><p>Fees</p>")) == "Fees"


def test_an_xml_source_is_hashed_whole(tmp_path):
    path = tmp_path / "act.xml"
    path.write_bytes(b'<Act><Title>Fees</Title><main>and</main><div id="content">charges</div></Act>')
    assert cq.source_hash(path, "text") == hashlib.sha256(b"Fees and charges").hexdigest()


def test_download(tmp_path, capsys, monkeypatch):
    calls = []

    class Response:
        def read(self, most=-1):
            return PAGE

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

    def fake_urlopen(request, timeout):
        calls.append((request.full_url, request.get_header("User-agent"), timeout))
        return Response()

    monkeypatch.setattr(cq.urllib.request, "urlopen", fake_urlopen)
    record = {
        "about": "made up",
        "sources": [
            {
                "file": "page.html",
                "url": URL,
                "sha256": page_digest(),
                "read_on": today(),
                "hash_of": "text",
            }
        ],
    }
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n', record=record)
    assert cq.main([str(rule)]) == 0
    assert calls == [(URL, "Mozilla/5.0 (compatible; check_quotations)", 60)]
    out = capsys.readouterr().out
    assert f"ok       page.html  (read {today()})" in out
    assert "1 quotations: 1 found, 0 not found" in out


def test_a_download_refused_under_this_name_is_asked_for_under_pythons_own(tmp_path, capsys, monkeypatch):
    class Response:
        def read(self, most=-1):
            return PAGE if most < 0 else PAGE[:most]

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

    names = []

    def fake_urlopen(request, timeout):
        names.append(request.get_header("User-agent"))
        if request.get_header("User-agent") is not None:
            raise cq.urllib.error.HTTPError(request.full_url, 403, "Forbidden", {}, None)
        return Response()

    monkeypatch.setattr(cq.urllib.request, "urlopen", fake_urlopen)
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n')
    assert cq.main([str(rule)]) == 0
    assert names == [cq.USER_AGENT, None]
    assert "1 quotations: 1 found, 0 not found" in capsys.readouterr().out


def test_a_download_refused_under_both_names_is_reported(tmp_path, capsys, monkeypatch):
    def fake_urlopen(request, timeout):
        raise cq.urllib.error.HTTPError(request.full_url, 403, "Forbidden", {}, None)

    monkeypatch.setattr(cq.urllib.request, "urlopen", fake_urlopen)
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n')
    assert cq.main([str(rule)]) == 1
    assert f"could not download {URL}: HTTP Error 403: Forbidden" in capsys.readouterr().out


def test_a_download_that_is_too_large_is_refused(tmp_path, capsys, monkeypatch):
    class Response:
        def read(self, most=-1):
            return PAGE if most < 0 else PAGE[:most]

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

    monkeypatch.setattr(cq, "LARGEST_SOURCE", 10)
    monkeypatch.setattr(cq.urllib.request, "urlopen", lambda request, timeout: Response())
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n')
    assert cq.main([str(rule)]) == 1
    out = capsys.readouterr().out
    assert f"could not download {URL}: more than 10 bytes" in out


def test_download_failure_is_reported(tmp_path, capsys, monkeypatch):
    def fake_urlopen(request, timeout):
        raise OSError("no route")

    monkeypatch.setattr(cq.urllib.request, "urlopen", fake_urlopen)
    rule = make_rule(tmp_path, readme='It says "The victim must be reimbursed".\n')
    assert cq.main([str(rule)]) == 1
    out = capsys.readouterr().out
    assert f"could not download {URL}: no route" in out


def test_pdf_source_with_patched_pdftotext(tmp_path, capsys, monkeypatch):
    sentence = "The victim must be reimbursed within five business days"
    pdf_bytes = b"%PDF-1.4 not a real pdf"
    monkeypatch.setattr(cq, "pdf_texts", lambda path: [sentence])
    record = {
        "about": "made up",
        "sources": [
            {
                "file": "doc.pdf",
                "url": URL,
                "sha256": hashlib.sha256(pdf_bytes).hexdigest(),
                "read_on": "2026-01-01",
            }
        ],
    }
    rule = make_rule(tmp_path, readme=f'Quoting the pdf: "{sentence}".\n', record=record)
    folder = tmp_path / "srcs"
    folder.mkdir()
    folder.joinpath("doc.pdf").write_bytes(pdf_bytes)
    assert run(rule, folder) == 0
    out = capsys.readouterr().out
    assert "ok       doc.pdf  (read 2026-01-01)" in out
    assert "1 quotations: 1 found" in out


def test_real_pdf_from_quotation_sources():
    folder = os.environ.get("QUOTATION_SOURCES")
    if not folder:
        pytest.skip("QUOTATION_SOURCES is not set")
    path = Path(folder) / "FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf"
    if not path.is_file():
        pytest.skip("the FPS rules PDF is not in QUOTATION_SOURCES")
    texts = cq.source_texts(path)
    assert cq.find([cq.normalise("The implementation date is 7 October 2024.")], texts)


# ---- the weekly watch ----------------------------------------------------------------------


def watched_rule(tmp_path, name, url, readme='It says "The victim must be reimbursed".\n', digest=None):
    """A made-up rule with one web page as its source, recorded as read."""
    rule = tmp_path / "rules" / name
    rule.mkdir(parents=True)
    (rule / "README.md").write_text(readme)
    (rule / "rule.json").write_text(json.dumps({"sources": [{"url": url}]}))
    source = {"file": "page.html", "url": url, "hash_of": "text", "read_on": "2026-01-01",
              "sha256": digest or page_digest()}
    (rule / "sources.json").write_text(json.dumps({"sources": [source]}))
    return rule


def serve(monkeypatch, pages):
    """Stand in for the web: `pages` maps a url to the bytes it serves, or to an error."""

    class Response:
        def __init__(self, body):
            self.body = body

        def read(self, most=-1):
            return self.body

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

    def fake_urlopen(request, timeout):
        answer = pages[request.full_url]
        if isinstance(answer, Exception):
            raise answer
        return Response(answer)

    monkeypatch.setattr(cq.urllib.request, "urlopen", fake_urlopen)


def refusal(url, code, reason):
    return cq.urllib.error.HTTPError(url, code, reason, None, None)


def test_watch_with_nothing_to_report(tmp_path, capsys, monkeypatch):
    rule = watched_rule(tmp_path, "steady", "https://example.test/steady")
    serve(monkeypatch, {"https://example.test/steady": PAGE})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 0
    assert "Nothing to report: every source of the 1 rules checked is unchanged" in report.read_text()
    assert "== rules/steady" in capsys.readouterr().out


def test_watch_reports_a_changed_source_for_a_person(tmp_path, capsys, monkeypatch):
    rule = watched_rule(tmp_path, "moved_on", "https://example.test/moved", digest="0" * 64)
    serve(monkeypatch, {"https://example.test/moved": PAGE})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 1
    text = report.read_text()
    assert "### rules/moved_on: needs a person" in text
    assert "CHANGED since it was read on 2026-01-01: page.html" in text
    assert "Could not be fetched" not in text


def test_watch_reports_a_quotation_no_longer_found(tmp_path, capsys, monkeypatch):
    rule = watched_rule(tmp_path, "reworded", "https://example.test/reworded",
                        readme='It says "The victim shall be repaid".\n')
    serve(monkeypatch, {"https://example.test/reworded": PAGE})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 1
    text = report.read_text()
    assert "### rules/reworded: needs a person" in text
    assert 'not found in the sources read README.md:1 "The victim shall be repaid"' in text


def test_watch_reports_a_source_that_could_not_be_fetched_as_that_and_not_as_a_change(
    tmp_path, capsys, monkeypatch
):
    url = "https://example.test/refused"
    rule = watched_rule(tmp_path, "refused", url)
    serve(monkeypatch, {url: refusal(url, 403, "Forbidden")})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 3
    text = report.read_text()
    assert "### Could not be fetched this time (not a change)" in text
    assert f"rules/refused: {url} (HTTP Error 403: Forbidden)" in text
    # The quotation could not be looked for, which is said once and is not a finding.
    assert "rules/refused: 1 quotation was not found in the sources that were read. It may be from a source that was not fetched, so it was not checked this time" in text
    assert "needs a person" not in text
    assert "CHANGED" not in text


def test_watch_treats_an_address_that_no_longer_answers_as_needing_a_person(tmp_path, capsys, monkeypatch):
    url = "https://example.test/gone"
    rule = watched_rule(tmp_path, "gone", url)
    serve(monkeypatch, {url: refusal(url, 404, "Not Found")})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 1
    text = report.read_text()
    assert "### rules/gone: needs a person" in text
    assert f"no longer at its address (HTTP Error 404: Not Found): {url}" in text
    assert "CHANGED" not in text
    assert "Could not be fetched" not in text


def test_watch_keeps_the_two_kinds_apart_across_rules(tmp_path, capsys, monkeypatch):
    steady = watched_rule(tmp_path, "steady", "https://example.test/steady")
    changed = watched_rule(tmp_path, "changed", "https://example.test/changed", digest="0" * 64)
    refused = watched_rule(tmp_path, "refused", "https://example.test/refused")
    serve(monkeypatch, {
        "https://example.test/steady": PAGE,
        "https://example.test/changed": PAGE,
        "https://example.test/refused": OSError("timed out"),
    })
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(steady), str(changed), str(refused)]) == 1
    text = report.read_text()
    person, _, unread = text.partition("### Could not be fetched this time (not a change)")
    assert "### rules/changed: needs a person" in person and "refused" not in person
    assert "rules/refused: https://example.test/refused (timed out)" in unread
    assert "steady" not in text


def test_watch_reports_a_record_that_needs_putting_right(tmp_path, capsys, monkeypatch):
    rule = watched_rule(tmp_path, "unrecorded", "https://example.test/unrecorded")
    (rule / "rule.json").write_text(json.dumps({"sources": [{"url": "https://example.test/other"}]}))
    serve(monkeypatch, {"https://example.test/unrecorded": PAGE})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 1
    assert "in rule.json but not once in sources.json: https://example.test/other" in report.read_text()


def test_watch_shows_what_a_server_said_as_plain_text(tmp_path, capsys, monkeypatch):
    url = "https://example.test/rude"
    rule = watched_rule(tmp_path, "rude", url)
    serve(monkeypatch, {url: refusal(url, 403, "```\n@someone look\n# heading")})
    report = tmp_path / "watch.md"
    assert cq.main(["--watch", str(report), str(rule)]) == 3
    block = report.read_text().split("```text\n")[1].split("\n```")[0]
    assert "`" not in block and "@" not in block and "\n#" not in block


def test_watch_checks_every_rule_with_a_record_when_none_is_named(tmp_path, monkeypatch):
    seen = []
    monkeypatch.setattr(cq, "watch", lambda rules, report: seen.append(rules) or 0)
    assert cq.main(["--watch", str(tmp_path / "watch.md")]) == 0
    names = [rule.name for rule in seen[0]]
    assert names == sorted(names)
    root = Path(cq.__file__).resolve().parent
    assert names == sorted(path.parent.name for path in (root / "rules").glob("*/sources.json"))
    assert "app_scam_reimbursement" in names


def test_watch_takes_no_sources_folder_and_records_nothing(tmp_path, capsys):
    with pytest.raises(SystemExit) as stopped:
        cq.main(["--watch", str(tmp_path / "watch.md"), "--record"])
    assert stopped.value.code == 2


def test_without_watch_exactly_one_rule_folder_is_named(capsys):
    with pytest.raises(SystemExit) as stopped:
        cq.main([])
    assert stopped.value.code == 2


# ---- strikethrough-aware HTML/PDF checks & CLI tools ---------------------------------------


def _build_synthetic_pdf(stream: str) -> bytes:
    """Build a minimal valid single-page PDF 1.4 using standard Helvetica font."""
    stream_bytes = stream.encode("latin-1")
    objs = [
        b"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
        b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
        (
            b"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
            b"/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>\nendobj\n"
        ),
        b"4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n",
        (
            f"5 0 obj\n<< /Length {len(stream_bytes)} >>\nstream\n".encode("latin-1")
            + stream_bytes
            + b"\nendstream\nendobj\n"
        ),
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for obj in objs:
        offsets.append(len(out))
        out.extend(obj)
    xref_pos = len(out)
    out.extend(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode("latin-1"))
    for off in offsets[1:]:
        out.extend(f"{off:010d} 00000 n \n".encode("latin-1"))
    out.extend(
        (
            f"trailer\n<< /Size {len(objs) + 1} /Root 1 0 R >>\n"
            f"startxref\n{xref_pos}\n%%EOF\n"
        ).encode("latin-1")
    )
    return bytes(out)


def _pdf_record(pdf_bytes: bytes, name: str = "doc.pdf") -> dict:
    return {
        "about": "synthetic pdf test",
        "sources": [
            {
                "file": name,
                "url": URL,
                "sha256": hashlib.sha256(pdf_bytes).hexdigest(),
                "read_on": "2026-12-14",
            }
        ],
    }


def test_html_struck_through_tags_and_style(tmp_path, capsys):
    html = (
        "<html><body><main>"
        "<p>A <del>financial instruments</del> financial instrument traded on a "
        "<span style='text-decoration: underline'>qualifying</span> trading venue; "
        "<s>and</s> <strike>deleted</strike> <span style=\"text-decoration: line-through\">old</span></p>"
        "</main></body></html>"
    ).encode("utf-8")
    sources = make_sources(tmp_path, html)
    digest = hashlib.sha256(cq.normalise(cq.content_text(html)).encode("utf-8")).hexdigest()

    def rec():
        r = bare_record()
        r["sources"][0].update(hash_of="text", sha256=digest, read_on=today())
        return r

    rule_ok = make_rule(
        tmp_path / "ok",
        readme='Enacted: "A financial instrument traded on a qualifying trading venue;".\n',
        record=rec(),
    )
    assert run(rule_ok, sources) == 0

    rule_bad = make_rule(
        tmp_path / "bad",
        readme='Bad quote: "a qualifying trading venue; and".\n',
        record=rec(),
    )
    assert run(rule_bad, sources) == 1
    out = capsys.readouterr().out
    assert "struck-through (deleted) text" in out
    assert "page.html" in out


def test_pdf_strikethrough_rejected_and_underline_accepted(tmp_path, capsys):
    # Helvetica 12pt at y=700: baseline y=700, ascender ~708.6, mid-height ~704.2
    # Line 1: "traded on a qualifying trading venue; and"
    # "qualifying" starts around x=133..186 (underline at y=698)
    # "and" starts around x=267..287 (strikethrough at y=703.8)
    stream = (
        "BT /F1 12 Tf 72 700 Td (traded on a qualifying trading venue; and) Tj ET\n"
        "133 698 53 0.6 re f\n"
        "267 703.6 21 0.6 re f\n"
    )
    pdf_bytes = _build_synthetic_pdf(stream)
    folder = tmp_path / "srcs"
    folder.mkdir()
    (folder / "doc.pdf").write_bytes(pdf_bytes)

    rule_clean = make_rule(
        tmp_path / "clean",
        readme='Enacted: "traded on a qualifying trading venue;".\n',
        record=_pdf_record(pdf_bytes),
    )
    assert run(rule_clean, folder) == 0

    rule_struck = make_rule(
        tmp_path / "struck",
        readme='Leaked deletion: "traded on a qualifying trading venue; and".\n',
        record=_pdf_record(pdf_bytes),
    )
    assert run(rule_struck, folder) == 1
    out = capsys.readouterr().out
    assert "struck-through (deleted) text" in out
    assert "doc.pdf, p. 1" in out


def test_pdf_partial_word_strikethrough(tmp_path, capsys):
    # Helvetica 12pt at y=700: "traded on a qualifying trading venue.; or"
    # Use individual Tj draws or single string; measure exact x of '.' and ';' in Helvetica:
    # Draw separate positioned tokens so exact coordinates are deterministic:
    # "venue" at x=72 (width ~32.7), "." at x=104.7 (width ~3.33), ";" at x=108.0 (width ~3.33)
    stream = (
        "BT /F1 12 Tf 72 700 Td (venue) Tj 32.7 0 Td (.) Tj 3.33 0 Td (;) Tj ET\n"
        "104.7 703.6 3.3 0.6 re f\n"
        "108.0 698.0 3.3 0.6 re f\n"
    )
    pdf_bytes = _build_synthetic_pdf(stream)
    folder = tmp_path / "srcs"
    folder.mkdir()
    (folder / "doc.pdf").write_bytes(pdf_bytes)

    rule_ok = make_rule(
        tmp_path / "ok",
        readme='Clean: "venue;".\n',
        record=_pdf_record(pdf_bytes),
    )
    assert run(rule_ok, folder) == 0

    rule_bad = make_rule(
        tmp_path / "bad",
        readme='With struck dot: "venue.;".\n',
        record=_pdf_record(pdf_bytes),
    )
    assert run(rule_bad, folder) == 1
    assert "struck-through (deleted) text" in capsys.readouterr().out


def test_pdf_missing_pdftocairo_fails_closed(tmp_path, capsys, monkeypatch):
    pdf_bytes = _build_synthetic_pdf("BT /F1 12 Tf 72 700 Td (hello world) Tj ET\n")
    folder = tmp_path / "srcs"
    folder.mkdir()
    (folder / "doc.pdf").write_bytes(pdf_bytes)
    rule = make_rule(tmp_path / "r", readme='Say "hello world".\n', record=_pdf_record(pdf_bytes))

    real_which = cq.shutil.which
    monkeypatch.setattr(
        cq.shutil, "which", lambda name: None if name == "pdftocairo" else real_which(name)
    )
    assert run(rule, folder) == 2
    assert "pdftocairo" in capsys.readouterr().out


def test_dump_redline_cli(tmp_path, capsys):
    stream = (
        "BT /F1 12 Tf 72 700 Td (traded on a qualifying trading venue; and) Tj ET\n"
        "133 698 53 0.6 re f\n"
        "267 703.6 21 0.6 re f\n"
    )
    pdf_path = tmp_path / "sample.pdf"
    pdf_path.write_bytes(_build_synthetic_pdf(stream))
    assert cq.main(["--dump-redline", str(pdf_path), "--pages", "1"]) == 0
    out = capsys.readouterr().out
    assert "=== Page 1 ===" in out
    assert "++qualifying++" in out
    assert "~~and~~" in out


def test_check_file_html_q_tags(tmp_path, capsys):
    stream = (
        "BT /F1 12 Tf 72 700 Td (traded on a qualifying trading venue; and) Tj ET\n"
        "133 698 53 0.6 re f\n"
        "267 703.6 21 0.6 re f\n"
    )
    pdf_bytes = _build_synthetic_pdf(stream)
    folder = tmp_path / "srcs"
    folder.mkdir()
    (folder / "doc.pdf").write_bytes(pdf_bytes)
    rule = make_rule(tmp_path / "r", readme="", record=_pdf_record(pdf_bytes))

    ok_html = tmp_path / "ok.html"
    ok_html.write_text("<html><body><p>It covers <q>traded on a qualifying trading venue;</q></p></body></html>")
    assert cq.main([str(rule), "--sources", str(folder), "--check-file", str(ok_html)]) == 0

    bad_html = tmp_path / "bad.html"
    bad_html.write_text("<html><body><p>It covers <q>traded on a qualifying trading venue; and</q></p></body></html>")
    assert cq.main([str(rule), "--sources", str(folder), "--check-file", str(bad_html)]) == 1
    out = capsys.readouterr().out
    assert "struck-through (deleted) text" in out
    assert "bad.html:1" in out


def test_pdf_bbox_control_chars_stripped(tmp_path, monkeypatch):
    xml = (
        b'<?xml version="1.0" encoding="UTF-8"?>\n'
        b'<html xmlns="http://www.w3.org/1999/xhtml"><body><doc>'
        b'<page width="612" height="792"><flow><block><line>'
        b'<word xMin="10" yMin="10" xMax="50" yMax="22">\x07financial</word>'
        b'</line></block></flow></page></doc></body></html>'
    )
    monkeypatch.setattr(cq, "_require_pdf_tools", lambda: None)
    monkeypatch.setattr(
        cq.subprocess,
        "run",
        lambda *a, **kw: type("Done", (), {"returncode": 0, "stdout": xml, "stderr": b""})(),
    )
    pages = cq.extract_pdf_word_pages(tmp_path / "dummy.pdf")
    assert len(pages) == 1
    assert pages[0][0].text == "financial"


def test_pdf_zero_gap_font_switch_joins_without_space():
    words = [
        cq.WordBox("MAR", 200.0, 637.5, 225.0, 650.8),
        cq.WordBox("15", 265.37, 637.5, 277.37, 650.8),
        cq.WordBox(",", 277.37, 636.67, 280.61, 651.0),
        cq.WordBox("where", 283.6, 637.5, 315.0, 650.8),
    ]
    clean, redline, _ = cq.clean_pdf_page(words, [], [])
    assert clean == "MAR 15, where"
    assert redline == "MAR 15, where"


def _pdf_rule(tmp_path, stream, readme):
    """A rule and a sources folder holding one synthetic PDF built from `stream`."""
    pdf_bytes = _build_synthetic_pdf(stream)
    folder = tmp_path / "srcs"
    folder.mkdir(parents=True)
    (folder / "doc.pdf").write_bytes(pdf_bytes)
    return make_rule(tmp_path / "r", readme=readme, record=_pdf_record(pdf_bytes)), folder


def test_an_unreadable_pdf_is_reported_and_the_run_goes_on(tmp_path, capsys, monkeypatch):
    html = b"<html><body>This is not a PDF.</body></html>"
    folder = tmp_path / "srcs"
    folder.mkdir()
    (folder / "doc.pdf").write_bytes(html)
    rule = make_rule(tmp_path / "r", readme='It says "not a PDF".\n', record=_pdf_record(html))
    assert run(rule, folder) == 1
    out = capsys.readouterr().out
    assert "could not read doc.pdf" in out
    assert "1 of the sources could not be read" in out
    assert "Traceback" not in out

    # An error raised later, while one PDF's text is being looked at, is the same.
    pdf_bytes = _build_synthetic_pdf("BT /F1 12 Tf 72 700 Td (hello world) Tj ET\n")
    (folder / "doc.pdf").write_bytes(pdf_bytes)
    rule = make_rule(tmp_path / "r2", readme='It says "hello world".\n', record=_pdf_record(pdf_bytes))

    def broken(path, page_num):
        raise cq.ET.ParseError("not well-formed\nsecond line")

    monkeypatch.setattr(cq, "extract_svg_page_geometry", broken)
    assert run(rule, folder) == 1
    out = capsys.readouterr().out
    assert out.count("could not read doc.pdf: not well-formed") == 1
    assert "1 of the sources could not be read" in out


def test_pdf_word_struck_before_a_comma_leaves_the_comma(tmp_path, capsys):
    # "and," is one word to pdftotext; only "and" (x 118.7 to 138.7) is struck.
    stream = (
        "BT /F1 12 Tf 72 700 Td (MAR 10 and, MAR 10A) Tj ET\n"
        "118.7 703.6 20 0.6 re f\n"
    )
    rule, folder = _pdf_rule(
        tmp_path, stream, 'True: "MAR 10, MAR 10A". Wrong: "MAR 10 MAR 10A".\n'
    )
    assert run(rule, folder) == 1
    out = capsys.readouterr().out
    assert "1 found, 1 not found" in out
    assert '"MAR 10 MAR 10A"' in out and '"MAR 10, MAR 10A"' not in out


def test_pdf_thick_stroke_is_a_shaded_band_not_a_strike(tmp_path, capsys):
    # A 19pt-wide line behind the text has no height of its own but paints a band.
    band = "BT /F1 12 Tf 72 700 Td (Our response:) Tj ET\n"
    shaded = "0.8 g 19 w 70 704 m 170 704 l S\n" + band
    rule, folder = _pdf_rule(tmp_path, shaded, 'Heading: "Our response:".\n')
    assert run(rule, folder) == 0
    # A thin stroked line through the text is still a strike.
    rule, folder = _pdf_rule(tmp_path / "t", "0.6 w 70 704 m 170 704 l S\n" + band, 'Heading: "Our response:".\n')
    assert run(rule, folder) == 1
    assert "struck-through (deleted) text" in capsys.readouterr().out


def test_pdf_dash_drawn_as_a_bar_is_not_struck_but_a_longer_bar_strikes_it(tmp_path, capsys):
    # The hyphen of "if - b" is at x 81.3 to 85.3; a small bar over it is the dash itself.
    text = "BT /F1 12 Tf 72 700 Td (if - b) Tj ET\n"
    rule, folder = _pdf_rule(tmp_path, text + "81.5 703.5 3.5 0.6 re f\n", 'Dash: "if - b".\n')
    assert run(rule, folder) == 0
    # A bar that runs on across the next word strikes the dash and that word.
    rule, folder = _pdf_rule(tmp_path / "t", text + "81.5 703.5 14 0.6 re f\n", 'Dash: "if - b".\n')
    assert run(rule, folder) == 1
    assert "struck-through (deleted) text" in capsys.readouterr().out


def test_pdf_words_hyphenated_across_a_line_break_are_joined(tmp_path, capsys):
    stream = (
        "BT /F1 12 Tf 72 700 Td (the avail-) Tj 0 -14 Td (able and long-) Tj "
        "0 -14 Td (term plan) Tj ET\n"
    )
    readme = 'Broken word: "the available". Real hyphen: "able and long-term plan".\n'
    rule, folder = _pdf_rule(tmp_path, stream, readme)
    assert run(rule, folder) == 0
    assert "2 quotations: 2 found, 0 not found" in capsys.readouterr().out
