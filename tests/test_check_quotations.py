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
