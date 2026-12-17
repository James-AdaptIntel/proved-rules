#!/usr/bin/env python3
"""Reproducible FCA FIRDS (2026-12-12) streaming XML -> SQLite verification pipeline.

Downloads (if missing and --fetch is set) and verifies SHA-256 checksums of:
  - FCA FIRDS FULINS files (O, E, C, F, D) for publication_date 2026-12-12
  - ISO 10383 Market Identifier Codes (MIC) CSV

Streams XML via xml.etree.ElementTree.iterparse into SQLite with explicit dated
validity checks on 2026-12-12 and ISO 10383 MIC filtering (excluding SINT/NSPD),
then generates cryptographic provenance manifests and empirical summary CSVs.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import hashlib
import json
import random
import re
import sqlite3
import subprocess
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

SNAPSHOT_DATE = "2026-12-12"
FCA_API_BASE = "https://api.data.fca.org.uk/fca_data_firds_files"
ISO_MIC_URL = "https://www.iso20022.org/sites/default/files/ISO10383_MIC/ISO10383_MIC.csv"

FIRDS_TARGET_FILES = [
    "FULINS_O_20261212_01of02.zip",
    "FULINS_O_20261212_02of02.zip",
    "FULINS_E_20261212_01of01.zip",
    "FULINS_C_20261212_01of01.zip",
    "FULINS_F_20261212_01of01.zip",
    "FULINS_D_20261212_01of03.zip",
    "FULINS_D_20261212_02of03.zip",
    "FULINS_D_20261212_03of03.zip",
]

AUTH_NS = "{urn:iso:std:iso:20022:tech:xsd:auth.017.001.02}"
HEAD_NS = "{urn:iso:std:iso:20022:tech:xsd:head.001.001.01}"
ISIN_RE = re.compile(r"^[A-Z]{2}[A-Z0-9]{9}[0-9]$")

QUALIFYING_MIC_CATEGORIES = frozenset({"RMKT", "MLTF", "OTFS"})
SAMPLE_SEED = 20261212
ALLOWED_DOWNLOAD_HOSTS = frozenset({"data.fca.org.uk", "www.iso20022.org"})
MAX_FIRDS_XML_BYTES = 2_000_000_000
NUMERIC_CELL_RE = re.compile(r"^-?\d+(?:\.\d+)?$")


def sha256_file(path: Path) -> tuple[int, str]:
    """Return (byte_size, sha256_hex) for a file on disk."""
    h = hashlib.sha256()
    total = 0
    with path.open("rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
            total += len(chunk)
    return total, h.hexdigest()


def parse_iso_date(raw: str | None) -> str | None:
    """Extract YYYY-MM-DD from ISO-8601 date/datetime strings like 2026-12-12Z."""
    if not raw:
        return None
    s = raw.strip()
    if len(s) >= 10 and s[4] == "-" and s[7] == "-":
        d = s[:10]
        if re.match(r"^\d{4}-\d{2}-\d{2}$", d):
            return d
    return None


def is_active_on_date(
    frst_trad_date: str | None,
    termntn_date: str | None,
    pub_from_date: str | None,
    pub_to_date: str | None,
    target_date: str,
) -> int:
    """Return 1 iff instrument-venue observation is active on target_date."""
    if frst_trad_date and frst_trad_date > target_date:
        return 0
    if termntn_date and termntn_date < target_date:
        return 0
    if pub_from_date and pub_from_date > target_date:
        return 0
    if pub_to_date and pub_to_date < target_date:
        return 0
    return 1


def fetch_fca_catalogue(snapshot_date: str) -> dict[str, dict]:
    """Query FCA FIRDS public catalogue API for 2026-12-12 FULINS files."""
    compact = snapshot_date.replace("-", "")
    catalogue: dict[str, dict] = {}
    for letter in ("O", "E", "C", "F", "D"):
        q = urllib.parse.quote(f"file_name:FULINS_{letter}_{compact}*")
        url = f"{FCA_API_BASE}?q={q}"
        req = urllib.request.Request(url, headers={"User-Agent": "curl/8.7.1"})
        with urllib.request.urlopen(req, timeout=30) as resp:
            payload = json.load(resp)
        for hit in payload.get("hits", {}).get("hits", []):
            src = hit.get("_source", {})
            fname = src.get("file_name")
            if fname:
                catalogue[fname] = {
                    "id": hit.get("_id"),
                    **src,
                }
    return catalogue


def load_or_fetch_files(
    cache_dir: Path,
    catalogue: dict[str, dict],
    do_fetch: bool,
) -> dict[str, str]:
    """Ensure all required FIRDS ZIPs and ISO MIC CSV exist in cache_dir."""
    cache_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
    meta_path = cache_dir / "retrieval_metadata.json"
    retrieval_meta: dict[str, str] = {}
    if meta_path.exists():
        retrieval_meta = json.loads(meta_path.read_text(encoding="utf-8"))

    targets: list[tuple[str, str]] = [("ISO10383_MIC.csv", ISO_MIC_URL)]
    for fname in FIRDS_TARGET_FILES:
        meta = catalogue.get(fname)
        url = meta["download_link"] if meta else f"https://data.fca.org.uk/artefacts/FIRDS/{fname}"
        targets.append((fname, url))

    for fname, url in targets:
        parsed_url = urllib.parse.urlparse(url)
        if parsed_url.scheme != "https" or (parsed_url.hostname or "").lower() not in ALLOWED_DOWNLOAD_HOSTS:
            raise ValueError(f"Refusing unexpected download URL for {fname}: {url!r}")
        dest = cache_dir / fname
        if not dest.exists() or dest.stat().st_size == 0:
            if not do_fetch:
                raise FileNotFoundError(
                    f"Missing cached file {dest}. Re-run with --fetch to download from {url}."
                )
            subprocess.run(
                [
                    "curl",
                    "-sSL",
                    "--fail",
                    "--proto",
                    "=https",
                    "--proto-redir",
                    "=https",
                    "--max-time",
                    "120",
                    "-o",
                    str(dest),
                    "--",
                    url,
                ],
                check=True,
            )
            retrieval_meta[fname] = dt.datetime.now(dt.timezone.utc).strftime(
                "%Y-%m-%dT%H:%M:%SZ"
            )
        elif fname not in retrieval_meta:
            mtime = dt.datetime.fromtimestamp(dest.stat().st_mtime, tz=dt.timezone.utc)
            retrieval_meta[fname] = mtime.strftime("%Y-%m-%dT%H:%M:%SZ")

    meta_path.write_text(json.dumps(retrieval_meta, indent=2) + "\n", encoding="utf-8")
    return retrieval_meta


def init_db(db_path: Path) -> sqlite3.Connection:
    """Create fresh SQLite database schema."""
    if db_path.exists():
        db_path.unlink()
    conn = sqlite3.connect(str(db_path))
    conn.execute("PRAGMA journal_mode = WAL")
    conn.execute("PRAGMA synchronous = OFF")
    conn.execute("PRAGMA temp_store = MEMORY")
    conn.executescript(
        """
        CREATE TABLE source_files (
            file_name TEXT PRIMARY KEY,
            dataset TEXT NOT NULL,
            file_id TEXT,
            part INTEGER,
            total_parts INTEGER,
            publication_date TEXT,
            last_refreshed TEXT,
            source_url TEXT NOT NULL,
            retrieved_at_utc TEXT NOT NULL,
            archive_bytes INTEGER NOT NULL,
            archive_sha256 TEXT NOT NULL,
            xml_name TEXT,
            xml_bytes INTEGER,
            xml_sha256 TEXT,
            records_parsed INTEGER NOT NULL,
            records_rejected INTEGER NOT NULL,
            redistribution_status TEXT NOT NULL
        );

        CREATE TABLE iso_mics (
            mic TEXT PRIMARY KEY,
            operating_mic TEXT,
            oprt_sgmt TEXT,
            market_name TEXT,
            legal_entity_name TEXT,
            lei TEXT,
            market_category_code TEXT,
            country_code TEXT,
            status TEXT,
            creation_date TEXT,
            expiry_date TEXT,
            is_uk_qualifying INTEGER NOT NULL,
            is_uk_rmkt INTEGER NOT NULL,
            is_uk_mltf_otfs INTEGER NOT NULL,
            is_uk_si INTEGER NOT NULL,
            is_uk_nspd INTEGER NOT NULL
        );

        CREATE TABLE firds_options (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            source_file TEXT NOT NULL,
            option_isin TEXT NOT NULL,
            full_name TEXT,
            cfi_code TEXT,
            notional_ccy TEXT,
            commodity_deriv_ind TEXT,
            issuer_lei TEXT,
            option_mic TEXT NOT NULL,
            issr_req TEXT,
            frst_trad_date TEXT,
            termntn_date TEXT,
            expiry_date TEXT,
            option_type TEXT,
            exercise_style TEXT,
            delivery_type TEXT,
            underlying_kind TEXT NOT NULL,
            underlying_isin TEXT,
            underlying_index_name TEXT,
            option_rca TEXT,
            rlvnt_tradg_vn TEXT,
            pub_from_date TEXT,
            pub_to_date TEXT,
            active_on_snapshot INTEGER NOT NULL
        );

        CREATE TABLE firds_option_basket_constituents (
            option_record_id INTEGER NOT NULL,
            option_isin TEXT NOT NULL,
            constituent_isin TEXT NOT NULL
        );

        CREATE TABLE instrument_venue_observations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            source_file TEXT NOT NULL,
            asset_class_file TEXT NOT NULL,
            instrument_isin TEXT NOT NULL,
            full_name TEXT,
            cfi_code TEXT,
            notional_ccy TEXT,
            issuer_lei TEXT,
            venue_mic TEXT NOT NULL,
            issr_req TEXT,
            frst_trad_date TEXT,
            termntn_date TEXT,
            pub_from_date TEXT,
            pub_to_date TEXT,
            rca TEXT,
            rlvnt_tradg_vn TEXT,
            active_on_snapshot INTEGER NOT NULL
        );
        """
    )
    return conn


def load_iso_mics(
    conn: sqlite3.Connection,
    csv_path: Path,
    retrieved_at_utc: str,
) -> dict:
    """Load ISO 10383 MIC register into iso_mics and return provenance entry."""
    archive_bytes, archive_sha256 = sha256_file(csv_path)
    parsed = 0
    rejected = 0
    rows: list[tuple] = []

    with csv_path.open("r", newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        for row in reader:
            mic = (row.get("MIC") or "").strip()
            if not mic:
                rejected += 1
                continue
            parsed += 1
            cat = (row.get("MARKET CATEGORY CODE") or "").strip()
            cc = (row.get("ISO COUNTRY CODE (ISO 3166)") or "").strip()
            status = (row.get("STATUS") or "").strip()
            is_gb = cc == "GB"
            is_active = status == "ACTIVE"
            is_uk_qual = 1 if (is_gb and is_active and cat in QUALIFYING_MIC_CATEGORIES) else 0
            is_uk_rmkt = 1 if (is_gb and is_active and cat == "RMKT") else 0
            is_uk_mltf_otfs = 1 if (is_gb and is_active and cat in ("MLTF", "OTFS")) else 0
            is_uk_si = 1 if (is_gb and cat == "SINT") else 0
            is_uk_nspd = 1 if (is_gb and cat == "NSPD") else 0
            rows.append(
                (
                    mic,
                    (row.get("OPERATING MIC") or "").strip(),
                    (row.get("OPRT/SGMT") or "").strip(),
                    (row.get("MARKET NAME-INSTITUTION DESCRIPTION") or "").strip(),
                    (row.get("LEGAL ENTITY NAME") or "").strip(),
                    (row.get("LEI") or "").strip(),
                    cat,
                    cc,
                    status,
                    (row.get("CREATION DATE") or "").strip(),
                    (row.get("EXPIRY DATE") or "").strip(),
                    is_uk_qual,
                    is_uk_rmkt,
                    is_uk_mltf_otfs,
                    is_uk_si,
                    is_uk_nspd,
                )
            )

    conn.executemany(
        """
        INSERT INTO iso_mics (
            mic, operating_mic, oprt_sgmt, market_name, legal_entity_name, lei,
            market_category_code, country_code, status, creation_date, expiry_date,
            is_uk_qualifying, is_uk_rmkt, is_uk_mltf_otfs, is_uk_si, is_uk_nspd
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        rows,
    )
    conn.commit()

    prov = {
        "publisher": "ISO 20022 Registration Authority (S.W.I.F.T. SC)",
        "dataset": "ISO 10383 Market Identifier Codes (MIC)",
        "file_id": "ISO10383_MIC.csv",
        "part": 1,
        "total_parts": 1,
        "source_url": ISO_MIC_URL,
        "retrieved_at_utc": retrieved_at_utc,
        "archive_bytes": archive_bytes,
        "archive_sha256": archive_sha256,
        "xml_name": None,
        "xml_bytes": None,
        "xml_sha256": None,
        "records_parsed": parsed,
        "records_rejected": rejected,
        "redistribution_status": (
            "Third-party reference list subject to ISO 10383 Terms of Use "
            "(https://www.iso20022.org/sites/default/files/2020-02/ISO10383_Terms_of_use.pdf); "
            "not mirrored in git repository."
        ),
    }
    conn.execute(
        """
        INSERT INTO source_files (
            file_name, dataset, file_id, part, total_parts, publication_date,
            last_refreshed, source_url, retrieved_at_utc, archive_bytes, archive_sha256,
            xml_name, xml_bytes, xml_sha256, records_parsed, records_rejected,
            redistribution_status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            "ISO10383_MIC.csv",
            prov["dataset"],
            prov["file_id"],
            1,
            1,
            None,
            None,
            ISO_MIC_URL,
            retrieved_at_utc,
            archive_bytes,
            archive_sha256,
            None,
            None,
            None,
            parsed,
            rejected,
            prov["redistribution_status"],
        ),
    )
    conn.commit()
    return prov


class HashingStream:
    """Wrap a binary zip member stream to compute exact XML byte length and SHA-256."""

    def __init__(self, inner) -> None:
        self._inner = inner
        self._hasher = hashlib.sha256()
        self.bytes_read = 0

    def read(self, size: int = -1) -> bytes:
        chunk = self._inner.read(size)
        if chunk:
            self._hasher.update(chunk)
            self.bytes_read += len(chunk)
        return chunk

    def hexdigest(self) -> str:
        return self._hasher.hexdigest()


def parse_part_info(fname: str) -> tuple[str, int, int]:
    """Parse FULINS_<ASSET>_<DATE>_<PART>of<TOTAL>.zip."""
    m = re.match(r"^FULINS_([A-Z])_(\d{8})_(\d+)of(\d+)\.zip$", fname)
    if not m:
        raise ValueError(f"Unexpected FIRDS filename format: {fname}")
    return m.group(1), int(m.group(3)), int(m.group(4))


def stream_firds_zip(
    conn: sqlite3.Connection,
    zip_path: Path,
    cat_entry: dict | None,
    retrieved_at_utc: str,
    snapshot_date: str,
) -> dict:
    """Stream-parse one FCA FIRDS FULINS ZIP into SQLite and return provenance dict."""
    fname = zip_path.name
    asset_letter, part, total_parts = parse_part_info(fname)
    archive_bytes, archive_sha256 = sha256_file(zip_path)

    parsed = 0
    rejected = 0
    is_option_file = asset_letter == "O"

    opt_batch: list[tuple] = []
    bskt_pending: list[tuple[int, str, list[str]]] = []
    obs_batch: list[tuple] = []
    rpt_date_seen: str | None = None

    with zipfile.ZipFile(zip_path, "r") as zf:
        xml_members = [n for n in zf.namelist() if n.lower().endswith(".xml")]
        if len(xml_members) != 1:
            raise RuntimeError(f"{fname}: expected 1 XML member, got {xml_members}")
        xml_name = xml_members[0]
        if zf.getinfo(xml_name).file_size > MAX_FIRDS_XML_BYTES:
            raise ValueError(f"{fname}: refusing XML member exceeding {MAX_FIRDS_XML_BYTES} bytes")
        with zf.open(xml_name, "r") as head_check:
            head_bytes = head_check.read(4096)
        if b"<!DOCTYPE" in head_bytes or b"<!ENTITY" in head_bytes:
            raise ValueError(f"{fname}: refusing XML with DTD or entity declarations")
        with zf.open(xml_name, "r") as raw_stream:
            hstream = HashingStream(raw_stream)
            for _, elem in ET.iterparse(hstream, events=("end",)):
                if elem.tag == f"{AUTH_NS}RptgPrd":
                    dt_txt = elem.findtext(f"{AUTH_NS}Dt")
                    if dt_txt:
                        rpt_date_seen = dt_txt.strip()
                elif elem.tag == f"{AUTH_NS}RefData":
                    isin = (elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}Id") or "").strip()
                    mic = (elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}Id") or "").strip()
                    if not ISIN_RE.match(isin) or not mic:
                        rejected += 1
                        elem.clear()
                        continue

                    parsed += 1
                    full_nm = elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}FullNm")
                    cfi = elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}ClssfctnTp")
                    ccy = elem.findtext(f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}NtnlCcy")
                    issr = elem.findtext(f"{AUTH_NS}Issr")
                    issr_req = elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}IssrReq")
                    frst_dt = parse_iso_date(
                        elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}FrstTradDt")
                    )
                    term_dt = parse_iso_date(
                        elem.findtext(f"{AUTH_NS}TradgVnRltdAttrbts/{AUTH_NS}TermntnDt")
                    )
                    rca = elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}RlvntCmptntAuthrty")
                    rtv = elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}RlvntTradgVn")
                    pub_from = parse_iso_date(
                        elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}FrDt")
                    )
                    pub_to = parse_iso_date(
                        elem.findtext(f"{AUTH_NS}TechAttrbts/{AUTH_NS}PblctnPrd/{AUTH_NS}ToDt")
                    )
                    active = is_active_on_date(frst_dt, term_dt, pub_from, pub_to, snapshot_date)

                    if is_option_file:
                        cmmdty = elem.findtext(
                            f"{AUTH_NS}FinInstrmGnlAttrbts/{AUTH_NS}CmmdtyDerivInd"
                        )
                        xpry_dt = parse_iso_date(
                            elem.findtext(f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}XpryDt")
                        )
                        opt_tp = elem.findtext(f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}OptnTp")
                        ex_style = elem.findtext(
                            f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}OptnExrcStyle"
                        )
                        dlvry_tp = elem.findtext(f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}DlvryTp")

                        und = elem.find(f"{AUTH_NS}DerivInstrmAttrbts/{AUTH_NS}UndrlygInstrm")
                        und_kind = "other"
                        und_isin = None
                        und_idx_nm = None
                        bskt_isins: list[str] = []

                        if und is not None:
                            sngl = und.find(f"{AUTH_NS}Sngl")
                            bskt = und.find(f"{AUTH_NS}Bskt")
                            if sngl is not None:
                                direct_isin = sngl.findtext(f"{AUTH_NS}ISIN")
                                indx_isin = sngl.findtext(f"{AUTH_NS}Indx/{AUTH_NS}ISIN")
                                if direct_isin:
                                    und_kind = "single_isin"
                                    und_isin = direct_isin.strip()
                                elif indx_isin or sngl.find(f"{AUTH_NS}Indx") is not None:
                                    und_kind = "single_index"
                                    und_isin = indx_isin.strip() if indx_isin else None
                                    und_idx_nm = sngl.findtext(
                                        f"{AUTH_NS}Indx/{AUTH_NS}Nm/{AUTH_NS}RefRate/{AUTH_NS}Nm"
                                    )
                            elif bskt is not None:
                                und_kind = "basket"
                                bskt_isins = [
                                    x.text.strip()
                                    for x in bskt.iter(f"{AUTH_NS}ISIN")
                                    if x.text and x.text.strip()
                                ]
                                if len(bskt_isins) == 1:
                                    und_isin = bskt_isins[0]

                        opt_batch.append(
                            (
                                fname,
                                isin,
                                full_nm,
                                cfi,
                                ccy,
                                cmmdty,
                                issr,
                                mic,
                                issr_req,
                                frst_dt,
                                term_dt,
                                xpry_dt,
                                opt_tp,
                                ex_style,
                                dlvry_tp,
                                und_kind,
                                und_isin,
                                und_idx_nm,
                                rca,
                                rtv,
                                pub_from,
                                pub_to,
                                active,
                            )
                        )
                        if bskt_isins:
                            bskt_pending.append((len(opt_batch) - 1, isin, bskt_isins))

                        if len(opt_batch) >= 5000:
                            _flush_options(conn, opt_batch, bskt_pending)
                    else:
                        obs_batch.append(
                            (
                                fname,
                                asset_letter,
                                isin,
                                full_nm,
                                cfi,
                                ccy,
                                issr,
                                mic,
                                issr_req,
                                frst_dt,
                                term_dt,
                                pub_from,
                                pub_to,
                                rca,
                                rtv,
                                active,
                            )
                        )
                        if len(obs_batch) >= 10000:
                            _flush_observations(conn, obs_batch)

                    elem.clear()

            # Drain any trailing bytes so XML SHA-256 covers the entire member
            while hstream.read(1024 * 1024):
                pass
            xml_bytes = hstream.bytes_read
            xml_sha256 = hstream.hexdigest()

    if opt_batch:
        _flush_options(conn, opt_batch, bskt_pending)
    if obs_batch:
        _flush_observations(conn, obs_batch)

    if rpt_date_seen != snapshot_date:
        raise RuntimeError(
            f"{fname}: expected RptgPrd Dt {snapshot_date}, observed {rpt_date_seen!r}"
        )

    source_url = (
        cat_entry["download_link"]
        if cat_entry and "download_link" in cat_entry
        else f"https://data.fca.org.uk/artefacts/FIRDS/{fname}"
    )
    file_id = str(cat_entry["id"]) if cat_entry and "id" in cat_entry else None
    pub_date = cat_entry.get("publication_date") if cat_entry else snapshot_date
    last_refreshed = cat_entry.get("last_refreshed") if cat_entry else None

    prov = {
        "publisher": "Financial Conduct Authority (FCA)",
        "dataset": f"FCA FIRDS Full Reference Data Snapshot (FULINS_{asset_letter})",
        "file_id": file_id,
        "file_name": fname,
        "part": part,
        "total_parts": total_parts,
        "publication_date": pub_date,
        "last_refreshed": last_refreshed,
        "source_url": source_url,
        "retrieved_at_utc": retrieved_at_utc,
        "archive_bytes": archive_bytes,
        "archive_sha256": archive_sha256,
        "xml_name": xml_name,
        "xml_bytes": xml_bytes,
        "xml_sha256": xml_sha256,
        "records_parsed": parsed,
        "records_rejected": rejected,
        "redistribution_status": (
            "Public FCA FIRDS reference-data dump subject to FCA terms "
            "(https://www.fca.org.uk/markets/transaction-reporting/instrument-reference-data); "
            "raw ZIP/XML dumps not mirrored in git repository."
        ),
    }

    conn.execute(
        """
        INSERT INTO source_files (
            file_name, dataset, file_id, part, total_parts, publication_date,
            last_refreshed, source_url, retrieved_at_utc, archive_bytes, archive_sha256,
            xml_name, xml_bytes, xml_sha256, records_parsed, records_rejected,
            redistribution_status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            fname,
            prov["dataset"],
            file_id,
            part,
            total_parts,
            pub_date,
            last_refreshed,
            source_url,
            retrieved_at_utc,
            archive_bytes,
            archive_sha256,
            xml_name,
            xml_bytes,
            xml_sha256,
            parsed,
            rejected,
            prov["redistribution_status"],
        ),
    )
    conn.commit()
    return prov


def _flush_options(
    conn: sqlite3.Connection,
    opt_batch: list[tuple],
    bskt_pending: list[tuple[int, str, list[str]]],
) -> None:
    cur = conn.cursor()
    cur.execute("SELECT COALESCE(MAX(id), 0) FROM firds_options")
    base_id = cur.fetchone()[0]
    cur.executemany(
        """
        INSERT INTO firds_options (
            source_file, option_isin, full_name, cfi_code, notional_ccy,
            commodity_deriv_ind, issuer_lei, option_mic, issr_req,
            frst_trad_date, termntn_date, expiry_date, option_type,
            exercise_style, delivery_type, underlying_kind, underlying_isin,
            underlying_index_name, option_rca, rlvnt_tradg_vn,
            pub_from_date, pub_to_date, active_on_snapshot
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        opt_batch,
    )
    if bskt_pending:
        b_rows = []
        for idx, oisin, uisins in bskt_pending:
            rec_id = base_id + idx + 1
            for u in uisins:
                b_rows.append((rec_id, oisin, u))
        cur.executemany(
            """
            INSERT INTO firds_option_basket_constituents (
                option_record_id, option_isin, constituent_isin
            ) VALUES (?, ?, ?)
            """,
            b_rows,
        )
    conn.commit()
    opt_batch.clear()
    bskt_pending.clear()


def _flush_observations(conn: sqlite3.Connection, obs_batch: list[tuple]) -> None:
    conn.executemany(
        """
        INSERT INTO instrument_venue_observations (
            source_file, asset_class_file, instrument_isin, full_name,
            cfi_code, notional_ccy, issuer_lei, venue_mic, issr_req,
            frst_trad_date, termntn_date, pub_from_date, pub_to_date,
            rca, rlvnt_tradg_vn, active_on_snapshot
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        obs_batch,
    )
    conn.commit()
    obs_batch.clear()


def create_indexes(conn: sqlite3.Connection) -> None:
    """Create analytical indexes and materialize helper summary views."""
    conn.executescript(
        """
        CREATE INDEX idx_opt_mic ON firds_options (option_mic);
        CREATE INDEX idx_opt_isin ON firds_options (option_isin);
        CREATE INDEX idx_opt_und ON firds_options (underlying_isin);
        CREATE INDEX idx_opt_mic_kind_und ON firds_options (option_mic, underlying_kind, underlying_isin);
        CREATE INDEX idx_bskt_opt ON firds_option_basket_constituents (option_record_id);
        CREATE INDEX idx_bskt_const ON firds_option_basket_constituents (constituent_isin);
        CREATE INDEX idx_obs_isin_active ON instrument_venue_observations (instrument_isin, active_on_snapshot, venue_mic);
        CREATE INDEX idx_obs_mic ON instrument_venue_observations (venue_mic);
        """
    )
    conn.commit()


def safe_csv_cell(value: object) -> object:
    if value is None or isinstance(value, (int, float)):
        return value
    s = str(value)
    if s and (s[0] in ("\t", "\r") or (s.lstrip(" \t\r")[:1] in ("=", "+", "-", "@") and not NUMERIC_CELL_RE.match(s))):
        return f"'{s}"
    return s


def write_csv(path: Path, headers: list[str], rows: list[tuple]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(headers)
        w.writerows([safe_csv_cell(cell) for cell in row] for row in rows)


def export_results(conn: sqlite3.Connection, out_dir: Path) -> None:
    """Compute and write empirical CSV outputs from SQLite."""
    results_dir = out_dir / "results"
    results_dir.mkdir(parents=True, exist_ok=True)

    # 1. RCA Distribution for XEUR options with GB-prefixed underlying ISIN
    # Includes both combined (all XML paths, reproducing 64,584) and decomposed by underlying_kind
    rca_rows = conn.execute(
        """
        SELECT
            'all_gb_underlying_paths' AS scope_slice,
            COALESCE(option_rca, '') AS option_rca,
            COUNT(*) AS record_count,
            COUNT(DISTINCT option_isin) AS option_count,
            COUNT(DISTINCT underlying_isin) AS underlying_count
        FROM firds_options
        WHERE option_mic = 'XEUR'
          AND (
            underlying_isin LIKE 'GB%'
            OR EXISTS (
                SELECT 1 FROM firds_option_basket_constituents b
                WHERE b.option_record_id = firds_options.id
                  AND b.constituent_isin LIKE 'GB%'
            )
          )
        GROUP BY option_rca

        UNION ALL

        SELECT
            underlying_kind AS scope_slice,
            COALESCE(option_rca, '') AS option_rca,
            COUNT(*) AS record_count,
            COUNT(DISTINCT option_isin) AS option_count,
            COUNT(DISTINCT underlying_isin) AS underlying_count
        FROM firds_options
        WHERE option_mic = 'XEUR'
          AND underlying_kind = 'single_isin'
          AND underlying_isin LIKE 'GB%'
        GROUP BY option_rca

        UNION ALL

        SELECT
            underlying_kind AS scope_slice,
            COALESCE(option_rca, '') AS option_rca,
            COUNT(*) AS record_count,
            COUNT(DISTINCT option_isin) AS option_count,
            COUNT(DISTINCT underlying_isin) AS underlying_count
        FROM firds_options
        WHERE option_mic = 'XEUR'
          AND underlying_kind = 'single_index'
          AND underlying_isin LIKE 'GB%'
        GROUP BY option_rca

        UNION ALL

        SELECT
            underlying_kind AS scope_slice,
            COALESCE(option_rca, '') AS option_rca,
            COUNT(*) AS record_count,
            COUNT(DISTINCT option_isin) AS option_count,
            COUNT(DISTINCT underlying_isin) AS underlying_count
        FROM firds_options
        WHERE option_mic = 'XEUR'
          AND underlying_kind = 'basket'
          AND EXISTS (
                SELECT 1 FROM firds_option_basket_constituents b
                WHERE b.option_record_id = firds_options.id
                  AND b.constituent_isin LIKE 'GB%'
          )
        GROUP BY option_rca
        ORDER BY scope_slice ASC, record_count DESC, option_rca ASC
        """
    ).fetchall()
    write_csv(
        results_dir / "rca_distribution.csv",
        ["scope_slice", "option_rca", "record_count", "option_count", "underlying_count"],
        rca_rows,
    )

    # 2. Population Funnel (strictly using EXISTS to avoid 1-to-many venue join inflation)
    funnel_queries: list[tuple[str, str, str]] = [
        (
            "01_all_firds_options",
            "All FULINS_O option records in 2026-12-12 snapshot",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            """,
        ),
        (
            "02_xeur_options",
            "Option records traded/admitted on Eurex (TradgVnRltdAttrbts/Id = XEUR)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR'
            """,
        ),
        (
            "02b_xeur_active_on_snapshot",
            "XEUR options active on 2026-12-12 (FrstTradDt <= 2026-12-12 <= TermntnDt)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR' AND active_on_snapshot = 1
            """,
        ),
        (
            "03a_xeur_explicit_single_isin",
            "XEUR options with explicit single-instrument underlying ISIN (UndrlygInstrm/Sngl/ISIN)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR' AND underlying_kind = 'single_isin'
            """,
        ),
        (
            "03b_xeur_explicit_index_isin",
            "XEUR options with single-index ISIN (UndrlygInstrm/Sngl/Indx/ISIN; Limb (c))",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR' AND underlying_kind = 'single_index'
            """,
        ),
        (
            "03c_xeur_basket_underlying",
            "XEUR options with basket underlying (UndrlygInstrm/Bskt; Limb (c))",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR' AND underlying_kind = 'basket'
            """,
        ),
        (
            "03d_xeur_other_underlying",
            "XEUR options without Sngl/ISIN, Sngl/Indx, or Bskt XML underlying structure (reconciles 669,019)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR' AND underlying_kind = 'other'
            """,
        ),
        (
            "04a_xeur_gb_prefix_all_paths",
            "XEUR options with GB-prefixed ISIN across any UndrlygInstrm path (reproduces 64,584)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR'
              AND (
                underlying_isin LIKE 'GB%'
                OR EXISTS (
                    SELECT 1 FROM firds_option_basket_constituents b
                    WHERE b.option_record_id = firds_options.id
                      AND b.constituent_isin LIKE 'GB%'
                )
              )
            """,
        ),
        (
            "04b_xeur_gb_prefix_single_isin",
            "XEUR options with GB-prefixed single-instrument underlying ISIN (Sngl/ISIN)",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR'
              AND underlying_kind = 'single_isin'
              AND underlying_isin LIKE 'GB%'
            """,
        ),
        (
            "05_xeur_single_isin_nongb_rca",
            "XEUR single-instrument underlying options with non-GB Upcoming RCA",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR'
              AND underlying_kind = 'single_isin'
              AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
            """,
        ),
        (
            "05b_xeur_gb_single_isin_nongb_rca",
            "XEUR GB-prefixed single-instrument underlying options with non-GB Upcoming RCA",
            """
            SELECT COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
            FROM firds_options
            WHERE option_mic = 'XEUR'
              AND underlying_kind = 'single_isin'
              AND underlying_isin LIKE 'GB%'
              AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
            """,
        ),
        (
            "06_underlying_resolved_in_firds_ecfd",
            "XEUR non-GB-RCA single-instrument options whose underlying resolves in FIRDS (E/C/F/D)",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1 FROM instrument_venue_observations v
                  WHERE v.instrument_isin = o.underlying_isin
              )
            """,
        ),
        (
            "07_active_qualifying_uk_venue_confirmed",
            "Resolved underlyings with active qualifying UK venue (RMKT/MLTF/OTFS, excl. SINT/NSPD) on 2026-12-12",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
            """,
        ),
        (
            "07b_active_uk_rmkt_only_confirmed",
            "Subset: active UK Regulated Market (RMKT, observed XLON) confirmed on 2026-12-12",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_rmkt = 1
              )
            """,
        ),
        (
            "08_no_direct_uk_venue_for_option",
            "Stage 7 options with NO direct qualifying UK venue for the option ISIN itself in FULINS_O",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
              AND NOT EXISTS (
                  SELECT 1
                  FROM firds_options o2
                  JOIN iso_mics m2 ON m2.mic = o2.option_mic
                  WHERE o2.option_isin = o.option_isin
                    AND o2.active_on_snapshot = 1
                    AND m2.is_uk_qualifying = 1
              )
            """,
        ),
        (
            "09_independent_uk_underlying_nexus_active_options",
            "Independent UK underlying nexus (Stage 8 AND option active on 2026-12-12)",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.active_on_snapshot = 1
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
              AND NOT EXISTS (
                  SELECT 1
                  FROM firds_options o2
                  JOIN iso_mics m2 ON m2.mic = o2.option_mic
                  WHERE o2.option_isin = o.option_isin
                    AND o2.active_on_snapshot = 1
                    AND m2.is_uk_qualifying = 1
              )
            """,
        ),
        (
            "09b_recorded_date_2028_04_03_survival_screen",
            "Stage 09 active options passing recorded-date >= 2028-04-03 screen (TermntnDt & XpryDt)",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.active_on_snapshot = 1
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND o.termntn_date >= '2028-04-03'
              AND o.expiry_date >= '2028-04-03'
              AND EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
              AND NOT EXISTS (
                  SELECT 1
                  FROM firds_options o2
                  JOIN iso_mics m2 ON m2.mic = o2.option_mic
                  WHERE o2.option_isin = o.option_isin
                    AND o2.active_on_snapshot = 1
                    AND m2.is_uk_qualifying = 1
              )
            """,
        ),
        (
            "10a_resolved_unconfirmed_no_qualifying_uk_venue",
            "Underlying resolved in FIRDS E/C/F/D but NO active qualifying UK venue on 2026-12-12",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1 FROM instrument_venue_observations v
                  WHERE v.instrument_isin = o.underlying_isin
              )
              AND NOT EXISTS (
                  SELECT 1
                  FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
            """,
        ),
        (
            "10b_unresolved_not_in_firds_ecfd",
            "Unresolved / insufficient info: explicit single_isin underlying absent from FIRDS E/C/F/D",
            """
            SELECT COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND NOT EXISTS (
                  SELECT 1 FROM instrument_venue_observations v
                  WHERE v.instrument_isin = o.underlying_isin
              )
            """,
        ),
    ]

    funnel_rows: list[tuple] = []
    for stage_id, desc, sql in funnel_queries:
        rec_cnt, opt_cnt, und_cnt = conn.execute(sql).fetchone()
        funnel_rows.append((stage_id, desc, rec_cnt, opt_cnt, und_cnt))

    write_csv(
        results_dir / "population_funnel.csv",
        ["stage_id", "description", "record_count", "distinct_option_isins", "distinct_underlying_isins"],
        funnel_rows,
    )

    # 3. Bidirectional Prefix x Venue Matrix (for XEUR single_isin options, non-GB RCA)
    matrix_rows = conn.execute(
        """
        WITH base AS (
            SELECT
                o.id,
                o.option_isin,
                o.option_rca,
                o.active_on_snapshot AS option_active,
                o.underlying_isin,
                CASE WHEN o.underlying_isin LIKE 'GB%' THEN 'GB_prefix' ELSE 'non_GB_prefix' END AS prefix_bucket,
                CASE
                    WHEN EXISTS (
                        SELECT 1
                        FROM instrument_venue_observations v
                        JOIN iso_mics m ON m.mic = v.venue_mic
                        WHERE v.instrument_isin = o.underlying_isin
                          AND v.active_on_snapshot = 1
                          AND m.is_uk_qualifying = 1
                    ) THEN 'confirmed_qualifying_uk_venue'
                    WHEN EXISTS (
                        SELECT 1
                        FROM instrument_venue_observations v
                        WHERE v.instrument_isin = o.underlying_isin
                    ) THEN 'resolved_no_qualifying_uk_venue'
                    ELSE 'unresolved_not_in_firds_ecfd'
                END AS venue_bucket,
                CASE
                    WHEN EXISTS (
                        SELECT 1
                        FROM instrument_venue_observations v
                        JOIN iso_mics m ON m.mic = v.venue_mic
                        WHERE v.instrument_isin = o.underlying_isin
                          AND v.active_on_snapshot = 1
                          AND m.is_uk_rmkt = 1
                    ) THEN 1 ELSE 0
                END AS has_uk_rmkt
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
        )
        SELECT
            prefix_bucket,
            venue_bucket,
            COUNT(*) AS record_count,
            COUNT(DISTINCT option_isin) AS distinct_option_isins,
            COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins,
            SUM(CASE WHEN option_active = 1 THEN 1 ELSE 0 END) AS active_option_records,
            SUM(has_uk_rmkt) AS records_with_uk_rmkt_underlying
        FROM base
        GROUP BY prefix_bucket, venue_bucket
        ORDER BY prefix_bucket ASC, venue_bucket ASC
        """
    ).fetchall()

    write_csv(
        results_dir / "bidirectional_matrix.csv",
        [
            "prefix_bucket",
            "venue_bucket",
            "record_count",
            "distinct_option_isins",
            "distinct_underlying_isins",
            "active_option_records",
            "records_with_uk_rmkt_underlying",
        ],
        matrix_rows,
    )

    # 4. Stratified Random Sample for Inspection across distinct underlying ISINs
    rng = random.Random(SAMPLE_SEED)
    underlying_summary = conn.execute(
        """
        WITH eligible_options AS (
            SELECT
                id,
                underlying_isin,
                option_isin,
                full_name,
                option_rca
            FROM firds_options
            WHERE option_mic = 'XEUR'
              AND underlying_kind = 'single_isin'
              AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
        ),
        opt_agg AS (
            SELECT
                underlying_isin,
                COUNT(*) AS option_record_count,
                COUNT(DISTINCT option_isin) AS distinct_option_isins,
                GROUP_CONCAT(DISTINCT COALESCE(option_rca, '')) AS option_rcas,
                MIN(option_isin) AS sample_option_isin
            FROM eligible_options
            GROUP BY underlying_isin
        ),
        representative_options AS (
            SELECT
                oa.*,
                (
                    SELECT eo.full_name
                    FROM eligible_options eo
                    WHERE eo.underlying_isin = oa.underlying_isin
                      AND eo.option_isin = oa.sample_option_isin
                    ORDER BY eo.id
                    LIMIT 1
                ) AS sample_option_full_name
            FROM opt_agg oa
        )
        SELECT
            oa.underlying_isin,
            CASE WHEN oa.underlying_isin LIKE 'GB%' THEN 'GB' ELSE SUBSTR(oa.underlying_isin, 1, 2) END AS isin_prefix,
            oa.option_record_count,
            oa.distinct_option_isins,
            oa.option_rcas,
            oa.sample_option_isin,
            oa.sample_option_full_name,
            COALESCE((
                SELECT GROUP_CONCAT(DISTINCT v.asset_class_file)
                FROM instrument_venue_observations v
                WHERE v.instrument_isin = oa.underlying_isin
            ), '') AS asset_class_files,
            COALESCE((
                SELECT MIN(v.full_name)
                FROM instrument_venue_observations v
                WHERE v.instrument_isin = oa.underlying_isin
            ), '') AS underlying_name,
            COALESCE((
                SELECT MIN(v.cfi_code)
                FROM instrument_venue_observations v
                WHERE v.instrument_isin = oa.underlying_isin
            ), '') AS underlying_cfi,
            COALESCE((
                SELECT GROUP_CONCAT(DISTINCT v.venue_mic)
                FROM instrument_venue_observations v
                JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = oa.underlying_isin
                  AND v.active_on_snapshot = 1
                  AND m.is_uk_rmkt = 1
            ), '') AS active_uk_rmkt_mics,
            COALESCE((
                SELECT GROUP_CONCAT(DISTINCT v.venue_mic)
                FROM instrument_venue_observations v
                JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = oa.underlying_isin
                  AND v.active_on_snapshot = 1
                  AND m.is_uk_mltf_otfs = 1
            ), '') AS active_uk_mltf_otfs_mics,
            COALESCE((
                SELECT GROUP_CONCAT(DISTINCT v.venue_mic || ':' || m.market_category_code)
                FROM instrument_venue_observations v
                JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = oa.underlying_isin
                  AND (m.is_uk_si = 1 OR m.is_uk_nspd = 1)
            ), '') AS excluded_uk_si_nspd_mics,
            COALESCE((
                SELECT GROUP_CONCAT(DISTINCT v.venue_mic || '(' || COALESCE(m.country_code, '?') || ')')
                FROM instrument_venue_observations v
                LEFT JOIN iso_mics m ON m.mic = v.venue_mic
                WHERE v.instrument_isin = oa.underlying_isin
                  AND v.active_on_snapshot = 1
                  AND COALESCE(m.country_code, '') <> 'GB'
            ), '') AS active_non_uk_mics
        FROM representative_options oa
        ORDER BY oa.underlying_isin ASC
        """
    ).fetchall()

    strata: dict[str, list[tuple]] = {
        "GB_confirmed_uk": [],
        "GB_unconfirmed_uk": [],
        "nonGB_confirmed_uk_rmkt": [],
        "nonGB_confirmed_uk_mltf_otfs_without_rmkt": [],
        "nonGB_unconfirmed_uk": [],
        "unresolved_not_in_ecfd": [],
    }

    for row in underlying_summary:
        (
            uisin, prefix, rec_cnt, opt_cnt, rcas, s_oisin, s_oname,
            ac_files, uname, ucfi, rmkt_mics, mltf_mics, si_nspd, non_uk
        ) = row
        is_gb = uisin.startswith("GB")
        resolved = bool(ac_files)
        has_rmkt = bool(rmkt_mics)
        has_mltf = bool(mltf_mics)
        has_uk = has_rmkt or has_mltf
        if not resolved:
            strata["unresolved_not_in_ecfd"].append(row)
        elif is_gb and has_uk:
            strata["GB_confirmed_uk"].append(row)
        elif is_gb and not has_uk:
            strata["GB_unconfirmed_uk"].append(row)
        elif (not is_gb) and has_rmkt:
            strata["nonGB_confirmed_uk_rmkt"].append(row)
        elif (not is_gb) and has_mltf:
            strata["nonGB_confirmed_uk_mltf_otfs_without_rmkt"].append(row)
        else:
            strata["nonGB_unconfirmed_uk"].append(row)

    quotas = {
        "GB_confirmed_uk": 12,
        "GB_unconfirmed_uk": 5,
        "nonGB_confirmed_uk_rmkt": 10,
        "nonGB_confirmed_uk_mltf_otfs_without_rmkt": 8,
        "nonGB_unconfirmed_uk": 5,
        "unresolved_not_in_ecfd": 5,
    }

    sampled_rows: list[tuple] = []
    for stratum_name, k in quotas.items():
        pool = strata[stratum_name]
        take = min(k, len(pool))
        chosen = sorted(rng.sample(pool, take), key=lambda r: r[0])
        is_positive = stratum_name in (
            "GB_confirmed_uk",
            "nonGB_confirmed_uk_rmkt",
            "nonGB_confirmed_uk_mltf_otfs_without_rmkt",
        )
        stratum_role = "positive_inspection_stratum" if is_positive else "negative_or_unresolved_control"
        for r in chosen:
            (
                uisin, prefix, rec_cnt, opt_cnt, rcas, s_oisin, s_oname,
                ac_files, uname, ucfi, rmkt_mics, mltf_mics, si_nspd, non_uk
            ) = r
            matched_row = conn.execute(
                """
                SELECT 1
                FROM firds_options
                WHERE option_mic = 'XEUR'
                  AND underlying_kind = 'single_isin'
                  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
                  AND underlying_isin = ?
                  AND option_isin = ?
                  AND full_name = ?
                LIMIT 1
                """,
                (uisin, s_oisin, s_oname),
            ).fetchone()
            if not matched_row:
                raise AssertionError(
                    f"Sample option pair mismatch for {uisin}: ({s_oisin}, {s_oname!r})"
                )
            if uisin == "GB0002374006":
                if s_oisin != "DE000F1P2C22" or s_oname != "GNS SI 20261218 PS AM C 1400 0":
                    raise AssertionError(
                        f"Diageo representative option mismatch: ({s_oisin}, {s_oname!r})"
                    )
            non_uk_trimmed = ",".join(non_uk.split(",")[:8]) if non_uk else ""
            if is_positive:
                consistency_check = "sqlite_uk_mic_present" if (rmkt_mics or mltf_mics) else "sqlite_unexpected_empty"
            elif stratum_name in ("GB_unconfirmed_uk", "nonGB_unconfirmed_uk"):
                consistency_check = "sqlite_no_uk_mic"
            else:
                consistency_check = "sqlite_unresolved_ecfd"
            evidence_src = "sqlite_dated_venue_audit_2026-12-12"
            sampled_rows.append(
                (
                    SAMPLE_SEED,
                    stratum_name,
                    uisin,
                    prefix,
                    uname,
                    ucfi,
                    ac_files,
                    rec_cnt,
                    opt_cnt,
                    rcas,
                    s_oisin,
                    s_oname,
                    rmkt_mics,
                    mltf_mics,
                    si_nspd,
                    non_uk_trimmed,
                    stratum_role,
                    consistency_check,
                    evidence_src,
                )
            )

    write_csv(
        results_dir / "sample_adjudication.csv",
        [
            "random_seed",
            "stratum",
            "underlying_isin",
            "isin_prefix",
            "underlying_name",
            "underlying_cfi",
            "asset_class_files",
            "xeur_option_records",
            "distinct_option_isins",
            "option_rcas",
            "sample_option_isin",
            "sample_option_full_name",
            "active_uk_rmkt_mics",
            "active_uk_mltf_otfs_mics",
            "excluded_uk_si_nspd_mics",
            "active_non_uk_mics_sample",
            "stratum_role",
            "sqlite_internal_consistency",
            "evidence_source",
        ],
        sampled_rows,
    )

    # 4a. Active Confirmed Option RCA Distribution (478,111 active options / 631 underlyings across 11 RCAs)
    active_confirmed_rca_rows = conn.execute(
        """
        SELECT
            COALESCE(o.option_rca, '') AS option_rca,
            COUNT(*) AS active_option_isins,
            COUNT(DISTINCT o.underlying_isin) AS distinct_underlying_isins
        FROM firds_options o
        WHERE o.option_mic = 'XEUR'
          AND o.active_on_snapshot = 1
          AND o.underlying_kind = 'single_isin'
          AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
          AND EXISTS (
              SELECT 1 FROM instrument_venue_observations v
              JOIN iso_mics m ON m.mic = v.venue_mic
              WHERE v.instrument_isin = o.underlying_isin
                AND v.active_on_snapshot = 1
                AND m.is_uk_qualifying = 1
          )
          AND NOT EXISTS (
              SELECT 1 FROM firds_options o2
              JOIN iso_mics m2 ON m2.mic = o2.option_mic
              WHERE o2.option_isin = o.option_isin
                AND o2.active_on_snapshot = 1
                AND m2.is_uk_qualifying = 1
          )
        GROUP BY o.option_rca
        ORDER BY active_option_isins DESC, option_rca ASC
        """
    ).fetchall()
    write_csv(
        results_dir / "active_confirmed_rca_distribution.csv",
        ["option_rca", "active_option_isins", "distinct_underlying_isins"],
        active_confirmed_rca_rows,
    )

    # 4b. Segment-level UK MTF/OTF Venue Concentration & Leave-One-Venue-Out Sensitivity
    # Omit ISO 10383 market_name / legal_entity_name text strings so MIT CSV carries MIC codes only.
    venue_rows = conn.execute(
        """
        WITH target_base AS (
            SELECT o.option_isin, o.underlying_isin
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.active_on_snapshot = 1
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1 FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
              AND NOT EXISTS (
                  SELECT 1 FROM firds_options o2
                  JOIN iso_mics m2 ON m2.mic = o2.option_mic
                  WHERE o2.option_isin = o.option_isin
                    AND o2.active_on_snapshot = 1
                    AND m2.is_uk_qualifying = 1
              )
        ),
        und_counts AS (
            SELECT underlying_isin, COUNT(DISTINCT option_isin) AS active_opt_cnt
            FROM target_base
            GROUP BY underlying_isin
        ),
        und_uk_mics AS (
            SELECT DISTINCT v.instrument_isin AS underlying_isin, v.venue_mic
            FROM instrument_venue_observations v
            JOIN iso_mics m ON m.mic = v.venue_mic
            JOIN und_counts uc ON uc.underlying_isin = v.instrument_isin
            WHERE v.active_on_snapshot = 1
              AND m.is_uk_qualifying = 1
        ),
        und_venue_cnt AS (
            SELECT underlying_isin, COUNT(*) AS uk_mic_count
            FROM und_uk_mics
            GROUP BY underlying_isin
        ),
        und_op_mics AS (
            SELECT DISTINCT v.instrument_isin AS underlying_isin, m.operating_mic
            FROM instrument_venue_observations v
            JOIN iso_mics m ON m.mic = v.venue_mic
            JOIN und_counts uc ON uc.underlying_isin = v.instrument_isin
            WHERE v.active_on_snapshot = 1
              AND m.is_uk_qualifying = 1
        ),
        und_op_cnt AS (
            SELECT underlying_isin, COUNT(*) AS op_mic_count
            FROM und_op_mics
            GROUP BY underlying_isin
        )
        SELECT
            uvm.venue_mic,
            m.operating_mic,
            m.market_category_code,
            COUNT(DISTINCT uvm.underlying_isin) AS active_underlyings,
            SUM(uc.active_opt_cnt) AS active_option_isins,
            SUM(CASE WHEN uvc.uk_mic_count = 1 THEN 1 ELSE 0 END) AS sole_mic_underlyings,
            SUM(CASE WHEN uvc.uk_mic_count = 1 THEN uc.active_opt_cnt ELSE 0 END) AS sole_mic_option_isins,
            SUM(CASE WHEN uoc.op_mic_count = 1 THEN 1 ELSE 0 END) AS sole_operating_mic_underlyings,
            SUM(CASE WHEN uoc.op_mic_count = 1 THEN uc.active_opt_cnt ELSE 0 END) AS sole_operating_mic_option_isins
        FROM und_uk_mics uvm
        JOIN iso_mics m ON m.mic = uvm.venue_mic
        JOIN und_counts uc ON uc.underlying_isin = uvm.underlying_isin
        JOIN und_venue_cnt uvc ON uvc.underlying_isin = uvm.underlying_isin
        JOIN und_op_cnt uoc ON uoc.underlying_isin = uvm.underlying_isin
        GROUP BY uvm.venue_mic, m.operating_mic, m.market_category_code
        ORDER BY active_option_isins DESC, active_underlyings DESC, uvm.venue_mic ASC
        """
    ).fetchall()

    write_csv(
        results_dir / "uk_venue_concentration.csv",
        [
            "venue_mic",
            "operating_mic",
            "market_category_code",
            "active_underlyings",
            "active_option_isins",
            "sole_mic_underlyings",
            "sole_mic_option_isins",
            "sole_operating_mic_underlyings",
            "sole_operating_mic_option_isins",
        ],
        venue_rows,
    )

    # 5. Deduplicated UK Operating-MIC Concentration & 5+ Operator Sensitivity
    op_mic_rows = conn.execute(
        """
        WITH target_base AS (
            SELECT o.option_isin, o.underlying_isin,
                   CASE WHEN EXISTS (
                       SELECT 1 FROM instrument_venue_observations v2
                       JOIN iso_mics m2 ON m2.mic = v2.venue_mic
                       WHERE v2.instrument_isin = o.underlying_isin
                         AND v2.active_on_snapshot = 1
                         AND m2.is_uk_rmkt = 1
                   ) THEN 1 ELSE 0 END AS has_rmkt
            FROM firds_options o
            WHERE o.option_mic = 'XEUR'
              AND o.active_on_snapshot = 1
              AND o.underlying_kind = 'single_isin'
              AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
              AND EXISTS (
                  SELECT 1 FROM instrument_venue_observations v
                  JOIN iso_mics m ON m.mic = v.venue_mic
                  WHERE v.instrument_isin = o.underlying_isin
                    AND v.active_on_snapshot = 1
                    AND m.is_uk_qualifying = 1
              )
              AND NOT EXISTS (
                  SELECT 1 FROM firds_options o2
                  JOIN iso_mics m2 ON m2.mic = o2.option_mic
                  WHERE o2.option_isin = o.option_isin
                    AND o2.active_on_snapshot = 1
                    AND m2.is_uk_qualifying = 1
              )
        ),
        und_counts AS (
            SELECT underlying_isin, has_rmkt, COUNT(DISTINCT option_isin) AS active_opt_cnt
            FROM target_base
            GROUP BY underlying_isin, has_rmkt
        ),
        und_op_mics AS (
            SELECT DISTINCT v.instrument_isin AS underlying_isin, m.operating_mic
            FROM instrument_venue_observations v
            JOIN iso_mics m ON m.mic = v.venue_mic
            JOIN und_counts uc ON uc.underlying_isin = v.instrument_isin
            WHERE v.active_on_snapshot = 1
              AND m.is_uk_qualifying = 1
        ),
        und_op_cnt AS (
            SELECT underlying_isin, COUNT(*) AS op_mic_count
            FROM und_op_mics
            GROUP BY underlying_isin
        )
        SELECT
            'operating_mic' AS slice,
            uom.operating_mic AS metric_key,
            COUNT(DISTINCT uom.underlying_isin) AS active_underlyings,
            SUM(uc.active_opt_cnt) AS active_option_isins,
            SUM(CASE WHEN uoc.op_mic_count = 1 THEN 1 ELSE 0 END) AS sole_operator_underlyings,
            SUM(CASE WHEN uoc.op_mic_count = 1 THEN uc.active_opt_cnt ELSE 0 END) AS sole_operator_option_isins,
            '' AS population_underlyings,
            '' AS population_option_isins
        FROM und_op_mics uom
        JOIN und_counts uc ON uc.underlying_isin = uom.underlying_isin
        JOIN und_op_cnt uoc ON uoc.underlying_isin = uom.underlying_isin
        GROUP BY uom.operating_mic

        UNION ALL

        SELECT
            'summary_5plus_operators' AS slice,
            'all_631_underlyings_5plus_ops' AS metric_key,
            SUM(CASE WHEN uoc.op_mic_count >= 5 THEN 1 ELSE 0 END),
            SUM(CASE WHEN uoc.op_mic_count >= 5 THEN uc.active_opt_cnt ELSE 0 END),
            '',
            '',
            COUNT(*),
            SUM(uc.active_opt_cnt)
        FROM und_counts uc
        JOIN und_op_cnt uoc ON uoc.underlying_isin = uc.underlying_isin

        UNION ALL

        SELECT
            'summary_5plus_operators' AS slice,
            'non_rmkt_563_underlyings_5plus_ops' AS metric_key,
            SUM(CASE WHEN uoc.op_mic_count >= 5 THEN 1 ELSE 0 END),
            SUM(CASE WHEN uoc.op_mic_count >= 5 THEN uc.active_opt_cnt ELSE 0 END),
            '',
            '',
            COUNT(*),
            SUM(uc.active_opt_cnt)
        FROM und_counts uc
        JOIN und_op_cnt uoc ON uoc.underlying_isin = uc.underlying_isin
        WHERE uc.has_rmkt = 0

        ORDER BY slice ASC, active_option_isins DESC, metric_key ASC
        """
    ).fetchall()

    write_csv(
        results_dir / "uk_operating_mic_concentration.csv",
        [
            "slice",
            "metric_key",
            "active_underlyings",
            "active_option_isins",
            "sole_operator_underlyings",
            "sole_operator_option_isins",
            "population_underlyings",
            "population_option_isins",
        ],
        op_mic_rows,
    )


def _verify_against_manifest(
    label: str,
    actual: dict,
    expected_by_name: dict[str, dict],
    manifest_path: Path,
    require_xml: bool,
) -> None:
    """Fail closed if computed archive/XML bytes, SHA-256, or parsed counts diverge from manifests/sources.json."""
    expected = expected_by_name.get(label)
    if expected is None:
        raise SystemExit(f"Manifest entry missing in {manifest_path}: {label!r}")
    required_fields = ["archive_bytes", "archive_sha256", "records_parsed", "records_rejected"]
    if require_xml:
        required_fields.extend(["xml_bytes", "xml_sha256"])
    for field in required_fields:
        exp_val = expected.get(field)
        act_val = actual.get(field)
        if exp_val is None:
            raise SystemExit(
                f"Manifest missing required field {field!r} for {label!r} in {manifest_path}."
            )
        if act_val != exp_val:
            raise SystemExit(
                f"Manifest verification FAILED for {label} ({field}): "
                f"expected={exp_val!r}, observed={act_val!r}. "
                f"Pass --write-manifest only when intentionally regenerating {manifest_path}."
            )
    print(f"Verified {label} against {manifest_path.name} (archive_sha256={actual['archive_sha256'][:12]}... OK)")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Stream FCA FIRDS 2026-12-12 XML and ISO 10383 MIC CSV into SQLite and export verified empirical tables."
    )
    parser.add_argument(
        "--cache-dir",
        type=Path,
        default=Path.home() / ".cache" / "proved-rules" / "firds_20261212",
        help="External cache directory for raw FIRDS ZIPs, ISO MIC CSV, and SQLite DB (must be outside git).",
    )
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
        help="Output research draft directory (for manifests/ and results/).",
    )
    parser.add_argument("--snapshot-date", default=SNAPSHOT_DATE)
    parser.add_argument(
        "--fetch",
        action="store_true",
        help="Download any missing raw FIRDS / ISO MIC files into --cache-dir.",
    )
    parser.add_argument(
        "--skip-db",
        action="store_true",
        help="Skip rebuilding SQLite from XML and only re-export CSV results from existing DB.",
    )
    parser.add_argument(
        "--write-manifest",
        action="store_true",
        help="Overwrite manifests/sources.json with computed hashes instead of verifying against it.",
    )
    args = parser.parse_args()

    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", args.snapshot_date):
        raise SystemExit(f"Invalid --snapshot-date format (expected YYYY-MM-DD): {args.snapshot_date!r}")
    dt.date.fromisoformat(args.snapshot_date)
    args.cache_dir.mkdir(parents=True, exist_ok=True, mode=0o700)

    db_path = args.cache_dir / f"firds_{args.snapshot_date.replace('-', '')}.sqlite"
    manifest_path = args.out_dir / "manifests" / "sources.json"
    expected_by_name: dict[str, dict] = {}
    if manifest_path.exists():
        loaded_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        for item in loaded_manifest.get("sources", []):
            key = item.get("file_name") or item.get("file_id")
            if key:
                expected_by_name[key] = item

    required_keys = {"ISO10383_MIC.csv", *FIRDS_TARGET_FILES}
    if not args.skip_db and not args.write_manifest:
        if not manifest_path.exists() or not expected_by_name:
            raise SystemExit(
                f"Missing or empty source manifest {manifest_path}. "
                f"Run with --write-manifest only when intentionally creating a new baseline."
            )
        missing_keys = sorted(required_keys - set(expected_by_name))
        if missing_keys:
            raise SystemExit(
                f"Manifest {manifest_path} is incomplete; missing keys: {missing_keys}"
            )

    if not args.skip_db:
        all_cached = all(
            (args.cache_dir / f).exists() and (args.cache_dir / f).stat().st_size > 0
            for f in ("ISO10383_MIC.csv", *FIRDS_TARGET_FILES)
        )
        if args.fetch or not all_cached:
            catalogue = fetch_fca_catalogue(args.snapshot_date)
        else:
            catalogue = {
                fname: {
                    "id": item.get("file_id"),
                    "publication_date": item.get("publication_date"),
                    "last_refreshed": item.get("last_refreshed"),
                    "download_link": item.get("source_url"),
                }
                for fname, item in expected_by_name.items()
                if fname in FIRDS_TARGET_FILES
            }

        retrieval_meta = load_or_fetch_files(args.cache_dir, catalogue, args.fetch)
        tmp_db_path = db_path.with_suffix(".sqlite.tmp")
        conn = init_db(tmp_db_path)
        try:
            manifest_entries: list[dict] = []

            mic_entry = load_iso_mics(
                conn,
                args.cache_dir / "ISO10383_MIC.csv",
                retrieval_meta["ISO10383_MIC.csv"],
            )
            if not args.write_manifest:
                _verify_against_manifest(
                    "ISO10383_MIC.csv", mic_entry, expected_by_name, manifest_path, require_xml=False
                )
            manifest_entries.append(mic_entry)

            for fname in FIRDS_TARGET_FILES:
                prov = stream_firds_zip(
                    conn,
                    args.cache_dir / fname,
                    catalogue.get(fname),
                    retrieval_meta[fname],
                    args.snapshot_date,
                )
                if not args.write_manifest:
                    _verify_against_manifest(
                        fname, prov, expected_by_name, manifest_path, require_xml=True
                    )
                manifest_entries.append(prov)
                print(
                    f"Parsed {fname}: parsed={prov['records_parsed']:,} "
                    f"rejected={prov['records_rejected']:,} xml_sha256={prov['xml_sha256'][:12]}..."
                )

            create_indexes(conn)
            conn.commit()
            conn.close()
            tmp_db_path.replace(db_path)
            conn = sqlite3.connect(str(db_path))

            if args.write_manifest:
                manifest_path.parent.mkdir(parents=True, exist_ok=True)
                manifest_doc = {
                    "snapshot_date": args.snapshot_date,
                    "generated_at_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "fca_catalogue_api": FCA_API_BASE,
                    "sources": manifest_entries,
                }
                manifest_path.write_text(json.dumps(manifest_doc, indent=2) + "\n", encoding="utf-8")
                print(f"Wrote manifest to {manifest_path}")
        except BaseException:
            conn.close()
            if tmp_db_path.exists():
                tmp_db_path.unlink()
            raise
    else:
        print(
            "[WARN] --skip-db exports CSVs from existing SQLite without re-verifying "
            "source archives against manifests/sources.json"
        )
        conn = sqlite3.connect(str(db_path))

    export_results(conn, args.out_dir)
    conn.close()
    print(f"Exported results to {args.out_dir / 'results'}")


if __name__ == "__main__":
    main()
