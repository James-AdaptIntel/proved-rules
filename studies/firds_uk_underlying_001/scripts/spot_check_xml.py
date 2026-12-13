#!/usr/bin/env python3
"""Independent raw-XML vs SQLite spot check for 8 Eurex options & underlyings.

Parses raw FCA FIRDS FULINS_O and FULINS_E ZIP archives and ISO10383_MIC.csv
directly with xml.etree.ElementTree.iterparse (zero imports from firds_verify.py),
compares every extracted option field and active qualifying UK MIC set verbatim
against firds_20261212.sqlite, and exports results/raw_xml_spot_check.csv.
"""

from __future__ import annotations

import argparse
import csv
import re
import sqlite3
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

SNAPSHOT_DATE = "2026-12-12"
AUTH_NS = "{urn:iso:std:iso:20022:tech:xsd:auth.017.001.02}"
MAX_FIRDS_XML_BYTES = 2_000_000_000

TARGET_OPTIONS: list[tuple[str, str, str]] = [
    ("DE000F1P2C22", "GB0002374006", "Diageo plc"),
    ("DE000C6JPUT0", "DE000A40ZVV0", "Ceconomy AG"),
    ("DE000F3CNNG6", "GB00BP6MXD84", "Shell plc"),
    ("DE000F4JGL66", "NL0010273215", "ASML Holding"),
    ("DE000F4KEPX6", "DE0007030009", "Rheinmetall AG"),
    ("DE000F4KUTR6", "DE000A0S9GB0", "Xetra-Gold"),
    ("DE000F4JGM81", "FR0000121667", "EssilorLuxottica"),
    ("DE000F4DCUB1", "FR0000121014", "LVMH"),
]


def parse_iso_date(raw: str | None) -> str | None:
    if not raw:
        return None
    s = raw.strip()
    if len(s) >= 10 and re.match(r"^\d{4}-\d{2}-\d{2}$", s[:10]):
        return s[:10]
    return None


def is_active_on_date(
    frst: str | None,
    term: str | None,
    p_fr: str | None,
    p_to: str | None,
    target_date: str,
) -> int:
    if frst and frst > target_date:
        return 0
    if term and term < target_date:
        return 0
    if p_fr and p_fr > target_date:
        return 0
    if p_to and p_to < target_date:
        return 0
    return 1


def load_uk_mics(csv_path: Path) -> tuple[set[str], set[str]]:
    rmkt_mics: set[str] = set()
    mltf_otfs_mics: set[str] = set()
    with csv_path.open("r", encoding="utf-8-sig", newline="") as f:
        for row in csv.DictReader(f):
            mic = (row.get("MIC") or "").strip()
            cc = (row.get("ISO COUNTRY CODE (ISO 3166)") or "").strip()
            status = (row.get("STATUS") or "").strip().upper()
            cat = (row.get("MARKET CATEGORY CODE") or "").strip().upper()
            if mic and cc == "GB" and status == "ACTIVE":
                if cat == "RMKT":
                    rmkt_mics.add(mic)
                elif cat in ("MLTF", "OTFS"):
                    mltf_otfs_mics.add(mic)
    return rmkt_mics, mltf_otfs_mics


def scan_zip_xml(
    zip_path: Path,
    target_opt_isins: set[str],
    target_und_isins: set[str],
    uk_rmkt: set[str],
    uk_mltf_otfs: set[str],
    snapshot_date: str,
) -> tuple[dict[str, dict], dict[str, dict[str, set[str]]]]:
    options_found: dict[str, dict] = {}
    und_mics: dict[str, dict[str, set[str]]] = {
        u: {"rmkt": set(), "mltf_otfs": set()} for u in target_und_isins
    }
    uk_all = uk_rmkt | uk_mltf_otfs

    with zipfile.ZipFile(zip_path, "r") as zf:
        xml_names = [n for n in zf.namelist() if n.lower().endswith(".xml")]
        if len(xml_names) != 1:
            raise RuntimeError(f"{zip_path.name}: expected 1 XML member, got {xml_names}")
        xml_name = xml_names[0]
        if zf.getinfo(xml_name).file_size > MAX_FIRDS_XML_BYTES:
            raise ValueError(f"{zip_path.name}: XML member exceeds {MAX_FIRDS_XML_BYTES} bytes")
        with zf.open(xml_name, "r") as head_f:
            head_bytes = head_f.read(4096)
        if b"<!DOCTYPE" in head_bytes or b"<!ENTITY" in head_bytes:
            raise ValueError(f"{zip_path.name}: refusing DTD/ENTITY declaration")

        with zf.open(xml_name, "r") as raw_stream:
            for _, elem in ET.iterparse(raw_stream, events=("end",)):
                if elem.tag != f"{AUTH_NS}RefData":
                    continue
                isin = (elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}Id") or "").strip()
                mic = (elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}Id") or "").strip()
                if isin in target_opt_isins and mic == "XEUR":
                    full_nm = (elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}FullNm") or "").strip()
                    frst = parse_iso_date(elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}FrstTradDt"))
                    term = parse_iso_date(elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}TermntnDt"))
                    p_fr = parse_iso_date(elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}FrDt"))
                    p_to = parse_iso_date(elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}ToDt"))
                    xpry = parse_iso_date(elem.findtext(f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}XpryDt"))
                    rca = (elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}RlvntCmptntAuthrty") or "").strip()
                    und = (elem.findtext(
                        f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}AsstClssSpcfcAttrbts/{AUTH_NS}Optn/{AUTH_NS}UndrlygInstrm/{AUTH_NS}Sngl/{AUTH_NS}ISIN"
                    ) or elem.findtext(
                        f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}UndrlygInstrm/{AUTH_NS}Sngl/{AUTH_NS}ISIN"
                    ) or "").strip()
                    options_found[isin] = {
                        "source_file": zip_path.name,
                        "option_isin": isin,
                        "full_name": full_nm,
                        "option_mic": mic,
                        "option_rca": rca,
                        "underlying_isin": und,
                        "termntn_date": term or "",
                        "expiry_date": xpry or "",
                        "active_on_snapshot": is_active_on_date(frst, term, p_fr, p_to, snapshot_date),
                    }
                if isin in target_und_isins and mic in uk_all:
                    frst = parse_iso_date(elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}FrstTradDt"))
                    term = parse_iso_date(elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}TermntnDt"))
                    p_fr = parse_iso_date(elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}FrDt"))
                    p_to = parse_iso_date(elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}ToDt"))
                    if is_active_on_date(frst, term, p_fr, p_to, snapshot_date) == 1:
                        if mic in uk_rmkt:
                            und_mics[isin]["rmkt"].add(mic)
                        else:
                            und_mics[isin]["mltf_otfs"].add(mic)
                elem.clear()
    return options_found, und_mics


def main() -> None:
    parser = argparse.ArgumentParser(description="Independent raw-XML 8-underlying spot check against SQLite.")
    parser.add_argument(
        "--cache-dir",
        type=Path,
        default=Path.home() / ".cache" / "proved-rules" / "firds_20261212",
    )
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
    )
    args = parser.parse_args()

    mic_csv = args.cache_dir / "ISO10383_MIC.csv"
    db_path = args.cache_dir / "firds_20261212.sqlite"
    opt_zips = [
        args.cache_dir / "FULINS_O_20261212_01of02.zip",
        args.cache_dir / "FULINS_O_20261212_02of02.zip",
    ]
    eq_zip = args.cache_dir / "FULINS_E_20261212_01of01.zip"
    for p in (mic_csv, db_path, *opt_zips, eq_zip):
        if not p.exists():
            raise SystemExit(f"Missing required cache artefact: {p}")

    uk_rmkt, uk_mltf_otfs = load_uk_mics(mic_csv)
    target_opt_isins = {t[0] for t in TARGET_OPTIONS}
    target_und_isins = {t[1] for t in TARGET_OPTIONS}

    xml_opts: dict[str, dict] = {}
    for oz in opt_zips:
        found, _ = scan_zip_xml(oz, target_opt_isins, set(), uk_rmkt, uk_mltf_otfs, SNAPSHOT_DATE)
        xml_opts.update(found)
    _, xml_und_mics = scan_zip_xml(eq_zip, set(), target_und_isins, uk_rmkt, uk_mltf_otfs, SNAPSHOT_DATE)

    conn = sqlite3.connect(str(db_path))
    rows_out: list[list[object]] = []
    all_matched = True

    for opt_isin, expected_und, label in TARGET_OPTIONS:
        xo = xml_opts.get(opt_isin)
        if not xo:
            raise SystemExit(f"Raw XML missing target option {opt_isin}")
        db_opt = conn.execute(
            """
            SELECT source_file, option_isin, full_name, option_mic, option_rca,
                   underlying_isin, COALESCE(termntn_date, ''), COALESCE(expiry_date, ''), active_on_snapshot
            FROM firds_options
            WHERE option_isin = ? AND option_mic = 'XEUR'
            """,
            (opt_isin,),
        ).fetchone()
        if not db_opt:
            raise SystemExit(f"SQLite missing target option {opt_isin}")

        db_rmkt = sorted(
            r[0] for r in conn.execute(
                """
                SELECT DISTINCT v.venue_mic
                FROM instrument_venue_observations v
                JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = ? AND v.active_on_snapshot = 1 AND m.is_uk_rmkt = 1
                """,
                (xo["underlying_isin"],),
            ).fetchall()
        )
        db_mltf = sorted(
            r[0] for r in conn.execute(
                """
                SELECT DISTINCT v.venue_mic
                FROM instrument_venue_observations v
                JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = ? AND v.active_on_snapshot = 1 AND m.is_uk_mltf_otfs = 1
                """,
                (xo["underlying_isin"],),
            ).fetchall()
        )
        db_und_file = conn.execute(
            "SELECT DISTINCT source_file FROM instrument_venue_observations WHERE instrument_isin = ?",
            (xo["underlying_isin"],),
        ).fetchall()
        und_files = ",".join(sorted(r[0] for r in db_und_file))

        xml_rmkt = sorted(xml_und_mics[xo["underlying_isin"]]["rmkt"])
        xml_mltf = sorted(xml_und_mics[xo["underlying_isin"]]["mltf_otfs"])
        match = (
            tuple(db_opt) == (
                xo["source_file"],
                xo["option_isin"],
                xo["full_name"],
                xo["option_mic"],
                xo["option_rca"],
                xo["underlying_isin"],
                xo["termntn_date"],
                xo["expiry_date"],
                xo["active_on_snapshot"],
            )
            and xo["underlying_isin"] == expected_und
            and db_rmkt == xml_rmkt
            and db_mltf == xml_mltf
        )
        if not match:
            all_matched = False

        rows_out.append([
            xo["option_isin"],
            xo["full_name"],
            xo["option_mic"],
            xo["option_rca"],
            xo["termntn_date"],
            xo["expiry_date"],
            xo["active_on_snapshot"],
            xo["underlying_isin"],
            label,
            xo["source_file"],
            und_files,
            len(xml_rmkt) + len(xml_mltf),
            ",".join(xml_rmkt),
            ",".join(xml_mltf),
            "true" if match else "false",
        ])

    conn.close()
    out_path = args.out_dir / "results" / "raw_xml_spot_check.csv"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    headers = [
        "option_isin",
        "full_name",
        "option_mic",
        "option_rca",
        "termntn_date",
        "expiry_date",
        "active_on_snapshot",
        "underlying_isin",
        "underlying_label",
        "option_source_file",
        "underlying_source_files",
        "active_uk_mic_count",
        "active_uk_rmkt_mics",
        "active_uk_mltf_otfs_mics",
        "sqlite_match",
    ]
    with out_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(headers)
        w.writerows(rows_out)

    print(f"Wrote {len(rows_out)} rows to {out_path} (all_matched={all_matched})")
    if not all_matched:
        raise SystemExit("Raw XML vs SQLite spot check mismatch!")


if __name__ == "__main__":
    main()
