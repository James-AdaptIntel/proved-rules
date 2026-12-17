-- Standalone SQL crosscheck for FCA FIRDS 2026-12-12 (Research Note 001, Gates 1-2 + Hardening)
-- Designed for SQLite DB built by scripts/firds_verify.py (~/.cache/proved-rules/firds_20261212/firds_20261212.sqlite).
-- Uses EXISTS subqueries / pre-aggregated CTEs so 1-to-many venue observations never inflate option counts.
--
-- Note on verification scope:
--   This script verifies the SQLite aggregation and venue joins directly inside the generated DB.
--   Full end-to-end replication from raw FCA FIRDS XML archives runs `python3 scripts/firds_verify.py`
--   (verifying cached files against `manifests/sources.json`, or `--fetch` to download missing files)
--   and `python3 scripts/spot_check_xml.py` directly on the `FULINS_*.zip` files.
--
-- Usage:
--   sqlite3 -header -column ~/.cache/proved-rules/firds_20261212/firds_20261212.sqlite < studies/firds_uk_underlying_001/sql/crosscheck.sql

-- ============================================================================
-- 0. SQL Hardening: Explicit Zero-Filled 3-Way option_rca Split & 4-Way Kind
-- ============================================================================
WITH rca_buckets(scope_slice, rca_bucket) AS (
    VALUES
        ('0a_xeur_all', 'GB'),
        ('0a_xeur_all', 'non_GB'),
        ('0a_xeur_all', 'unknown'),
        ('0b_xeur_single_isin', 'GB'),
        ('0b_xeur_single_isin', 'non_GB'),
        ('0b_xeur_single_isin', 'unknown')
),
xeur_tagged AS (
    SELECT
        option_isin,
        underlying_isin,
        underlying_kind,
        active_on_snapshot,
        CASE
            WHEN option_rca IS NULL OR TRIM(option_rca) = '' THEN 'unknown'
            WHEN TRIM(option_rca) = 'GB' THEN 'GB'
            ELSE 'non_GB'
        END AS rca_bucket
    FROM firds_options
    WHERE option_mic = 'XEUR'
)
SELECT
    rb.scope_slice,
    rb.rca_bucket,
    COALESCE(COUNT(x.option_isin), 0) AS all_records,
    COUNT(DISTINCT x.option_isin) AS distinct_option_isins,
    COUNT(DISTINCT CASE WHEN x.active_on_snapshot = 1 THEN x.option_isin END) AS active_option_isins,
    COUNT(DISTINCT x.underlying_isin) AS distinct_underlying_isins
FROM rca_buckets rb
LEFT JOIN xeur_tagged x
    ON x.rca_bucket = rb.rca_bucket
   AND (rb.scope_slice = '0a_xeur_all' OR x.underlying_kind = 'single_isin')
GROUP BY rb.scope_slice, rb.rca_bucket
ORDER BY rb.scope_slice ASC, rb.rca_bucket ASC;

SELECT
    '0c_xeur_underlying_kind_all' AS scope_slice,
    COALESCE(NULLIF(TRIM(underlying_kind), ''), '<missing>') AS underlying_kind,
    COUNT(*) AS all_records,
    COUNT(DISTINCT option_isin) AS distinct_option_isins,
    COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN option_isin END) AS active_option_isins,
    COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins
FROM firds_options
WHERE option_mic = 'XEUR'
GROUP BY COALESCE(NULLIF(TRIM(underlying_kind), ''), '<missing>')
ORDER BY all_records DESC;

-- ============================================================================
-- 1. Gate 1: XEUR + GB% Underlying RCA Distribution (All Paths vs By Kind)
-- ============================================================================
SELECT
    '1a_all_gb_underlying_paths' AS query_section,
    COALESCE(o.option_rca, '') AS option_rca,
    COUNT(*) AS record_count,
    COUNT(DISTINCT o.option_isin) AS distinct_option_isins,
    COUNT(DISTINCT o.underlying_isin) AS distinct_underlying_isins
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND (
      o.underlying_isin LIKE 'GB%'
      OR EXISTS (
          SELECT 1
          FROM firds_option_basket_constituents b
          WHERE b.option_record_id = o.id
            AND b.constituent_isin LIKE 'GB%'
      )
  )
GROUP BY o.option_rca
ORDER BY record_count DESC, option_rca ASC;

SELECT
    '1b_by_underlying_kind_' || o.underlying_kind AS query_section,
    COALESCE(o.option_rca, '') AS option_rca,
    COUNT(*) AS record_count,
    COUNT(DISTINCT o.option_isin) AS distinct_option_isins,
    COUNT(DISTINCT o.underlying_isin) AS distinct_underlying_isins
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND (
      o.underlying_isin LIKE 'GB%'
      OR (
          o.underlying_kind = 'basket'
          AND EXISTS (
              SELECT 1
              FROM firds_option_basket_constituents b
              WHERE b.option_record_id = o.id
                AND b.constituent_isin LIKE 'GB%'
          )
      )
  )
GROUP BY o.underlying_kind, o.option_rca
ORDER BY o.underlying_kind ASC, record_count DESC, option_rca ASC;

-- ============================================================================
-- 2. Gate 2: Strictly Sequential Population Funnel (All Records + Active ISINs)
--    Includes active single-instrument Eurex option denominator (525,584 / 896)
--    and Stage 09b recorded-date 3 April 2028 (MAR 14) survival screen.
-- ============================================================================
DROP TABLE IF EXISTS temp_xeur_funnel;
CREATE TEMP TABLE temp_xeur_funnel AS
SELECT
    o.id,
    o.option_isin,
    o.underlying_isin,
    o.underlying_kind,
    o.option_rca,
    o.active_on_snapshot,
    o.termntn_date,
    o.expiry_date,
    CASE WHEN EXISTS (
        SELECT 1 FROM instrument_venue_observations v
        WHERE v.instrument_isin = o.underlying_isin
    ) THEN 1 ELSE 0 END AS und_in_ecfd,
    CASE WHEN EXISTS (
        SELECT 1 FROM instrument_venue_observations v
        JOIN iso_mics m ON m.mic = v.venue_mic
        WHERE v.instrument_isin = o.underlying_isin
          AND v.active_on_snapshot = 1
          AND m.is_uk_qualifying = 1
    ) THEN 1 ELSE 0 END AS und_uk_qual,
    CASE WHEN EXISTS (
        SELECT 1 FROM instrument_venue_observations v
        JOIN iso_mics m ON m.mic = v.venue_mic
        WHERE v.instrument_isin = o.underlying_isin
          AND v.active_on_snapshot = 1
          AND m.is_uk_rmkt = 1
    ) THEN 1 ELSE 0 END AS und_uk_rmkt,
    CASE WHEN EXISTS (
        SELECT 1 FROM firds_options o2
        JOIN iso_mics m2 ON m2.mic = o2.option_mic
        WHERE o2.option_isin = o.option_isin
          AND o2.active_on_snapshot = 1
          AND m2.is_uk_qualifying = 1
    ) THEN 1 ELSE 0 END AS opt_direct_uk
FROM firds_options o
WHERE o.option_mic = 'XEUR';

SELECT '01_all_firds_options' AS stage_id,
       COUNT(*) AS all_records,
       SUM(CASE WHEN active_on_snapshot = 1 THEN 1 ELSE 0 END) AS active_option_isins,
       COUNT(DISTINCT underlying_isin) AS all_distinct_underlyings,
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END) AS active_distinct_underlyings
FROM firds_options

UNION ALL
SELECT '02_xeur_options',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel

UNION ALL
SELECT '03a_xeur_explicit_single_isin',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'

UNION ALL
SELECT '05_xeur_single_isin_nongb_rca',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')

UNION ALL
SELECT '06_underlying_resolved_in_firds_ecfd',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_in_ecfd = 1

UNION ALL
SELECT '07_active_qualifying_uk_venue_confirmed',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1

UNION ALL
SELECT '07b_active_uk_rmkt_only_confirmed',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_rmkt = 1

UNION ALL
SELECT '08_no_direct_uk_venue_for_option',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1
  AND opt_direct_uk = 0

UNION ALL
SELECT '09_independent_uk_underlying_nexus_active_options',
       SUM(active_on_snapshot),
       SUM(active_on_snapshot),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1
  AND opt_direct_uk = 0
  AND active_on_snapshot = 1

UNION ALL
SELECT '09b_recorded_date_2028_04_03_survival_screen',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT underlying_isin)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1
  AND opt_direct_uk = 0
  AND active_on_snapshot = 1
  AND termntn_date >= '2028-04-03'
  AND expiry_date >= '2028-04-03'

UNION ALL
SELECT '10a_resolved_unconfirmed_no_qualifying_uk_venue',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_in_ecfd = 1
  AND und_uk_qual = 0

UNION ALL
SELECT '10b_unresolved_not_in_firds_ecfd',
       COUNT(*),
       SUM(active_on_snapshot),
       COUNT(DISTINCT underlying_isin),
       COUNT(DISTINCT CASE WHEN active_on_snapshot = 1 THEN underlying_isin END)
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_in_ecfd = 0;

-- ============================================================================
-- 3. Stage 09b Date-Field Audit (TermntnDt, XpryDt, and Missing Dates)
-- ============================================================================
SELECT
    COUNT(*) AS stage09_active_total,
    SUM(CASE WHEN termntn_date IS NULL OR TRIM(termntn_date) = '' THEN 1 ELSE 0 END) AS missing_termntn_date,
    SUM(CASE WHEN expiry_date IS NULL OR TRIM(expiry_date) = '' THEN 1 ELSE 0 END) AS missing_expiry_date,
    SUM(CASE WHEN expiry_date < '2026-12-12' THEN 1 ELSE 0 END) AS active_past_expiry,
    SUM(CASE WHEN termntn_date >= '2028-04-03' THEN 1 ELSE 0 END) AS termntn_ge_2028_04_03,
    SUM(CASE WHEN expiry_date >= '2028-04-03' THEN 1 ELSE 0 END) AS expiry_ge_2028_04_03,
    SUM(CASE WHEN termntn_date >= '2028-04-03' AND expiry_date >= '2028-04-03' THEN 1 ELSE 0 END) AS both_ge_2028_04_03,
    SUM(CASE WHEN termntn_date >= '2028-04-03' AND expiry_date >= '2028-04-03' AND underlying_isin LIKE 'GB%' THEN 1 ELSE 0 END) AS surviving_gb_prefix,
    SUM(CASE WHEN termntn_date >= '2028-04-03' AND expiry_date >= '2028-04-03' AND underlying_isin NOT LIKE 'GB%' THEN 1 ELSE 0 END) AS surviving_nongb_prefix,
    COUNT(DISTINCT CASE WHEN termntn_date >= '2028-04-03' AND expiry_date >= '2028-04-03' THEN underlying_isin END) AS surviving_distinct_underlyings
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1
  AND opt_direct_uk = 0
  AND active_on_snapshot = 1;

-- ============================================================================
-- 4. UK MTF/OTF Venue Concentration & Leave-One-Venue-Out Sensitivity
--    (Matches results/uk_venue_concentration.csv)
-- ============================================================================
WITH und_counts AS (
    SELECT underlying_isin, COUNT(DISTINCT option_isin) AS active_opt_cnt
    FROM temp_xeur_funnel
    WHERE underlying_kind = 'single_isin'
      AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
      AND und_uk_qual = 1
      AND opt_direct_uk = 0
      AND active_on_snapshot = 1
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
ORDER BY active_option_isins DESC, active_underlyings DESC, uvm.venue_mic ASC;

-- ============================================================================
-- 4b. Deduplicated UK Operating-MIC Union & 5+ Operator Sensitivity
--     (Matches results/uk_operating_mic_concentration.csv)
-- ============================================================================
WITH target_base AS (
    SELECT o.option_isin, o.underlying_isin,
           CASE WHEN EXISTS (
               SELECT 1 FROM instrument_venue_observations v2
               JOIN iso_mics m2 ON m2.mic = v2.venue_mic
               WHERE v2.instrument_isin = o.underlying_isin
                 AND v2.active_on_snapshot = 1
                 AND m2.is_uk_rmkt = 1
           ) THEN 1 ELSE 0 END AS has_rmkt
    FROM temp_xeur_funnel o
    WHERE o.underlying_kind = 'single_isin'
      AND COALESCE(TRIM(o.option_rca), '') NOT IN ('', 'GB')
      AND o.und_uk_qual = 1
      AND o.opt_direct_uk = 0
      AND o.active_on_snapshot = 1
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
ORDER BY slice ASC, active_option_isins DESC, metric_key ASC;

-- ============================================================================
-- 5. Three-Tier UK Venue Evidence Sensitivity (Stage 09 Active Options)
-- ============================================================================
WITH target_base AS (
    SELECT option_isin, underlying_isin,
           CASE WHEN underlying_isin LIKE 'GB%' THEN 1 ELSE 0 END AS is_gb_und
    FROM temp_xeur_funnel
    WHERE underlying_kind = 'single_isin'
      AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
      AND und_uk_qual = 1
      AND opt_direct_uk = 0
      AND active_on_snapshot = 1
),
und_flags AS (
    SELECT
        v.instrument_isin AS underlying_isin,
        MAX(CASE WHEN m.is_uk_rmkt = 1 THEN 1 ELSE 0 END) AS has_tier1_rmkt,
        MAX(CASE WHEN m.is_uk_qualifying = 1 AND m.operating_mic IN ('XLON', 'BCXE', 'AQXE', 'TRQX') THEN 1 ELSE 0 END) AS has_tier2a_exch_mtf,
        MAX(CASE WHEN m.is_uk_qualifying = 1 AND m.operating_mic IN ('XLON', 'BCXE', 'AQXE', 'TRQX', 'SGMX', 'XIEL') THEN 1 ELSE 0 END) AS has_tier2b_major_mtf,
        MAX(CASE WHEN m.is_uk_qualifying = 1 THEN 1 ELSE 0 END) AS has_tier3_all_uk
    FROM instrument_venue_observations v
    JOIN iso_mics m ON m.mic = v.venue_mic
    WHERE v.active_on_snapshot = 1
      AND v.instrument_isin IN (SELECT DISTINCT underlying_isin FROM target_base)
    GROUP BY v.instrument_isin
)
SELECT 'Tier1_UK_RMKT_all_observed_XLON' AS evidence_tier,
       COUNT(*) AS active_options,
       COUNT(DISTINCT tb.underlying_isin) AS distinct_underlyings,
       SUM(tb.is_gb_und) AS gb_prefix_options,
       SUM(1 - tb.is_gb_und) AS non_gb_prefix_options
FROM target_base tb
JOIN und_flags uf ON uf.underlying_isin = tb.underlying_isin
WHERE uf.has_tier1_rmkt = 1

UNION ALL
SELECT 'Tier2a_XLON_plus_BCXE_AQXE_TRQX_XLOM',
       COUNT(*), COUNT(DISTINCT tb.underlying_isin), SUM(tb.is_gb_und), SUM(1 - tb.is_gb_und)
FROM target_base tb
JOIN und_flags uf ON uf.underlying_isin = tb.underlying_isin
WHERE uf.has_tier2a_exch_mtf = 1

UNION ALL
SELECT 'Tier2b_Tier2a_plus_SGMX_XIEL',
       COUNT(*), COUNT(DISTINCT tb.underlying_isin), SUM(tb.is_gb_und), SUM(1 - tb.is_gb_und)
FROM target_base tb
JOIN und_flags uf ON uf.underlying_isin = tb.underlying_isin
WHERE uf.has_tier2b_major_mtf = 1

UNION ALL
SELECT 'Tier3_All_ISO_UK_Qualifying_RMKT_MLTF_OTFS',
       COUNT(*), COUNT(DISTINCT tb.underlying_isin), SUM(tb.is_gb_und), SUM(1 - tb.is_gb_und)
FROM target_base tb
JOIN und_flags uf ON uf.underlying_isin = tb.underlying_isin
WHERE uf.has_tier3_all_uk = 1;

-- ============================================================================
-- 6. Gate 2: Bidirectional Prefix x Venue Matrix (single_isin, non-GB RCA)
-- ============================================================================
SELECT
    CASE WHEN underlying_isin LIKE 'GB%' THEN 'GB_prefix' ELSE 'non_GB_prefix' END AS prefix_bucket,
    CASE
        WHEN und_uk_qual = 1 THEN 'confirmed_qualifying_uk_venue'
        WHEN und_in_ecfd = 1 THEN 'resolved_no_qualifying_uk_venue'
        ELSE 'unresolved_not_in_firds_ecfd'
    END AS venue_bucket,
    COUNT(*) AS record_count,
    COUNT(DISTINCT option_isin) AS distinct_option_isins,
    COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins,
    SUM(CASE WHEN active_on_snapshot = 1 THEN 1 ELSE 0 END) AS active_option_records,
    SUM(und_uk_rmkt) AS records_with_uk_rmkt_underlying
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
GROUP BY prefix_bucket, venue_bucket
ORDER BY prefix_bucket ASC, venue_bucket ASC;

-- ============================================================================
-- 7. Supplemental Published Figure Checks (RCA Split, Prefixes, Operator Histogram,
--    FTSE/MSCI Indices, Excluded SINT/NSPD Counts, and Snapshot Expiry/TermntnDt Audit)
-- ============================================================================

-- 7a. 11-Authority RCA split of the 478,111 active confirmed options & 631 underlyings
--     (Matches results/active_confirmed_rca_distribution.csv)
SELECT
    '7a_active_confirmed_rca' AS check_id,
    COALESCE(option_rca, '') AS option_rca,
    COUNT(*) AS active_option_isins,
    COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND und_uk_qual = 1
  AND opt_direct_uk = 0
  AND active_on_snapshot = 1
GROUP BY option_rca
ORDER BY active_option_isins DESC, option_rca ASC;

-- 7b. Non-GB-prefix UK-RMKT options by underlying ISIN country prefix (IE/JE/ES/FR/LU/XS)
SELECT
    '7b_nongb_prefix_uk_rmkt' AS check_id,
    SUBSTR(underlying_isin, 1, 2) AS isin_prefix,
    COUNT(*) AS total_option_records,
    SUM(CASE WHEN active_on_snapshot = 1 THEN 1 ELSE 0 END) AS active_option_isins,
    COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND underlying_isin NOT LIKE 'GB%'
  AND und_uk_rmkt = 1
GROUP BY SUBSTR(underlying_isin, 1, 2)
ORDER BY total_option_records DESC, isin_prefix ASC;

-- 7c. Distinct qualifying UK operating-MIC count distribution across 631 confirmed underlyings
--     (Reproduces 320 on 7 operators and 254 on 8-12 operators)
WITH confirmed_unds AS (
    SELECT DISTINCT underlying_isin
    FROM temp_xeur_funnel
    WHERE underlying_kind = 'single_isin'
      AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
      AND und_uk_qual = 1
      AND opt_direct_uk = 0
      AND active_on_snapshot = 1
),
op_cnts AS (
    SELECT cu.underlying_isin, COUNT(DISTINCT m.operating_mic) AS op_mic_count
    FROM confirmed_unds cu
    JOIN instrument_venue_observations v ON v.instrument_isin = cu.underlying_isin AND v.active_on_snapshot = 1
    JOIN iso_mics m ON m.mic = v.venue_mic AND m.is_uk_qualifying = 1
    GROUP BY cu.underlying_isin
)
SELECT
    '7c_operator_histogram' AS check_id,
    op_mic_count,
    COUNT(*) AS distinct_underlyings
FROM op_cnts
GROUP BY op_mic_count
ORDER BY op_mic_count ASC;

-- 7d. Gate 1 GB-prefixed single_index decomposition (FTSE 100 vs MSCI across 23 indices)
SELECT
    '7d_gb_prefix_index_split' AS check_id,
    CASE
        WHEN UPPER(COALESCE(underlying_index_name, '')) LIKE '%FTSE%' THEN 'FTSE'
        WHEN UPPER(COALESCE(underlying_index_name, '')) LIKE '%MSCI%' THEN 'MSCI'
        ELSE 'OTHER'
    END AS index_family,
    COUNT(*) AS record_count,
    COUNT(DISTINCT underlying_isin) AS distinct_index_isins
FROM firds_options
WHERE option_mic = 'XEUR'
  AND underlying_kind = 'single_index'
  AND underlying_isin LIKE 'GB%'
GROUP BY index_family
ORDER BY record_count DESC;

-- 7e. Excluded UK SINT & NSPD active observations (per MIC & category) & 0 sole reliance check across all 912 underlyings
SELECT
    '7e_excluded_uk_si_nspd' AS check_id,
    v.venue_mic,
    m.market_category_code,
    COUNT(*) AS active_venue_observations,
    COUNT(DISTINCT v.instrument_isin) AS distinct_underlyings,
    (
        SELECT COUNT(DISTINCT tf.underlying_isin)
        FROM temp_xeur_funnel tf
        WHERE tf.underlying_kind = 'single_isin'
          AND COALESCE(TRIM(tf.option_rca), '') NOT IN ('', 'GB')
          AND tf.und_uk_qual = 0
          AND EXISTS (
              SELECT 1 FROM instrument_venue_observations v2
              JOIN iso_mics m2 ON m2.mic = v2.venue_mic
              WHERE v2.instrument_isin = tf.underlying_isin
                AND (m2.is_uk_si = 1 OR m2.is_uk_nspd = 1)
          )
    ) AS all_912_underlyings_relying_solely_on_si_nspd_or_inactive
FROM instrument_venue_observations v
JOIN iso_mics m ON m.mic = v.venue_mic
WHERE v.active_on_snapshot = 1
  AND (m.is_uk_si = 1 OR m.is_uk_nspd = 1)
  AND v.instrument_isin IN (
      SELECT DISTINCT underlying_isin
      FROM temp_xeur_funnel
      WHERE underlying_kind = 'single_isin'
        AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  )
GROUP BY v.venue_mic, m.market_category_code
ORDER BY active_venue_observations DESC, v.venue_mic ASC;

-- 7f. Full XEUR expiry (< 2026-12-12) all vs inactive, and active single_isin NULL TermntnDt audit (all 525,584 rows)
SELECT
    '7f_xeur_date_integrity' AS check_id,
    (SELECT COUNT(*) FROM temp_xeur_funnel WHERE expiry_date IS NOT NULL AND TRIM(expiry_date) != '' AND expiry_date < '2026-12-12') AS xeur_all_past_expiry_2026_12_12,
    (SELECT COUNT(*) FROM temp_xeur_funnel WHERE active_on_snapshot = 0 AND expiry_date IS NOT NULL AND TRIM(expiry_date) != '' AND expiry_date < '2026-12-12') AS xeur_inactive_past_expiry_2026_12_12,
    (SELECT COUNT(*) FROM temp_xeur_funnel WHERE active_on_snapshot = 1 AND underlying_kind = 'single_isin' AND (termntn_date IS NULL OR TRIM(termntn_date) = '')) AS active_single_isin_null_termntn_date,
    (SELECT COUNT(*) FROM temp_xeur_funnel WHERE active_on_snapshot = 1 AND underlying_kind = 'single_isin' AND (expiry_date IS NULL OR TRIM(expiry_date) = '')) AS active_single_isin_null_expiry_date,
    (SELECT COUNT(*) FROM temp_xeur_funnel WHERE active_on_snapshot = 1 AND underlying_kind = 'single_isin' AND expiry_date < '2026-12-12') AS active_single_isin_past_expiry;

-- 7g. Confirmed underlyings with open-ended (TermntnDt IS NULL) qualifying UK observations
WITH confirmed AS (
    SELECT DISTINCT underlying_isin
    FROM temp_xeur_funnel
    WHERE underlying_kind = 'single_isin'
      AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
      AND active_on_snapshot = 1
      AND und_uk_qual = 1
      AND opt_direct_uk = 0
)
SELECT
    '7g_open_ended_uk_obs' AS check_id,
    COUNT(*) AS confirmed_underlyings,
    SUM(CASE WHEN EXISTS (
        SELECT 1
        FROM instrument_venue_observations v
        JOIN iso_mics m ON m.mic = v.venue_mic
        WHERE v.instrument_isin = c.underlying_isin
          AND v.active_on_snapshot = 1
          AND m.is_uk_qualifying = 1
          AND v.termntn_date IS NULL
    ) THEN 1 ELSE 0 END) AS open_ended_underlyings
FROM confirmed c;

-- 7h. Recorded-date 3 April 2028 survival screen decomposed by underlying ISIN prefix
SELECT
    '7h_survival_screen_by_prefix' AS check_id,
    CASE WHEN underlying_isin LIKE 'GB%' THEN 'GB' ELSE 'non_GB' END AS prefix_bucket,
    COUNT(DISTINCT option_isin) AS option_isins,
    COUNT(DISTINCT underlying_isin) AS underlying_isins
FROM temp_xeur_funnel
WHERE underlying_kind = 'single_isin'
  AND COALESCE(TRIM(option_rca), '') NOT IN ('', 'GB')
  AND active_on_snapshot = 1
  AND und_uk_qual = 1
  AND opt_direct_uk = 0
  AND termntn_date >= '2028-04-03'
  AND expiry_date >= '2028-04-03'
GROUP BY prefix_bucket
ORDER BY prefix_bucket ASC;
