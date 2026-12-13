-- Standalone boring SQL crosscheck for FCA FIRDS 2026-12-12 (Research Note 001, Gates 1-2)
-- Designed for SQLite DB built by scripts/firds_verify.py (/tmp/firds_20261212/firds_20261212.sqlite).
-- Uses EXISTS subqueries throughout so 1-to-many venue observations never inflate option counts.
--
-- Usage:
--   sqlite3 -header -column /tmp/firds_20261212/firds_20261212.sqlite < sql/crosscheck.sql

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
-- 2. Gate 2: Full Population Funnel (with EXISTS to prevent join inflation)
-- ============================================================================
SELECT '01_all_firds_options' AS stage_id,
       COUNT(*) AS record_count,
       COUNT(DISTINCT option_isin) AS distinct_option_isins,
       COUNT(DISTINCT underlying_isin) AS distinct_underlying_isins
FROM firds_options

UNION ALL
SELECT '02_xeur_options',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR'

UNION ALL
SELECT '02b_xeur_active_on_snapshot',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR' AND active_on_snapshot = 1

UNION ALL
SELECT '03a_xeur_explicit_single_isin',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR' AND underlying_kind = 'single_isin'

UNION ALL
SELECT '03b_xeur_explicit_index_isin',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR' AND underlying_kind = 'single_index'

UNION ALL
SELECT '03c_xeur_basket_underlying',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR' AND underlying_kind = 'basket'

UNION ALL
SELECT '04a_xeur_gb_prefix_all_paths',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND (
      o.underlying_isin LIKE 'GB%'
      OR EXISTS (
          SELECT 1 FROM firds_option_basket_constituents b
          WHERE b.option_record_id = o.id AND b.constituent_isin LIKE 'GB%'
      )
  )

UNION ALL
SELECT '04b_xeur_gb_prefix_single_isin',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR'
  AND underlying_kind = 'single_isin'
  AND underlying_isin LIKE 'GB%'

UNION ALL
SELECT '05_xeur_single_isin_nongb_rca',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR'
  AND underlying_kind = 'single_isin'
  AND COALESCE(option_rca, '') <> 'GB'

UNION ALL
SELECT '05b_xeur_gb_single_isin_nongb_rca',
       COUNT(*), COUNT(DISTINCT option_isin), COUNT(DISTINCT underlying_isin)
FROM firds_options
WHERE option_mic = 'XEUR'
  AND underlying_kind = 'single_isin'
  AND underlying_isin LIKE 'GB%'
  AND COALESCE(option_rca, '') <> 'GB'

UNION ALL
SELECT '06_underlying_resolved_in_firds_ecfd',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
  AND EXISTS (
      SELECT 1 FROM instrument_venue_observations v
      WHERE v.instrument_isin = o.underlying_isin
  )

UNION ALL
SELECT '07_active_qualifying_uk_venue_confirmed',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
  AND EXISTS (
      SELECT 1
      FROM instrument_venue_observations v
      JOIN iso_mics m ON m.mic = v.venue_mic
      WHERE v.instrument_isin = o.underlying_isin
        AND v.active_on_snapshot = 1
        AND m.is_uk_qualifying = 1
  )

UNION ALL
SELECT '07b_active_uk_rmkt_only_confirmed',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
  AND EXISTS (
      SELECT 1
      FROM instrument_venue_observations v
      JOIN iso_mics m ON m.mic = v.venue_mic
      WHERE v.instrument_isin = o.underlying_isin
        AND v.active_on_snapshot = 1
        AND m.is_uk_rmkt = 1
  )

UNION ALL
SELECT '08_no_direct_uk_venue_for_option',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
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

UNION ALL
SELECT '09_independent_uk_underlying_nexus_active_options',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.active_on_snapshot = 1
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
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

UNION ALL
SELECT '10a_resolved_unconfirmed_no_qualifying_uk_venue',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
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

UNION ALL
SELECT '10b_unresolved_not_in_firds_ecfd',
       COUNT(*), COUNT(DISTINCT o.option_isin), COUNT(DISTINCT o.underlying_isin)
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
  AND NOT EXISTS (
      SELECT 1 FROM instrument_venue_observations v
      WHERE v.instrument_isin = o.underlying_isin
  );

-- ============================================================================
-- 3. Gate 2: Bidirectional Prefix x Venue Matrix (single_isin, non-GB RCA)
-- ============================================================================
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
      AND COALESCE(o.option_rca, '') <> 'GB'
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
ORDER BY prefix_bucket ASC, venue_bucket ASC;

-- ============================================================================
-- 4. Confirmed UK-Underlying Breakdown by Option RCA and Underlying ISIN Prefix
-- ============================================================================
SELECT
    o.option_rca,
    SUBSTR(o.underlying_isin, 1, 2) AS underlying_prefix,
    COUNT(*) AS record_count,
    COUNT(DISTINCT o.option_isin) AS distinct_option_isins,
    COUNT(DISTINCT o.underlying_isin) AS distinct_underlying_isins
FROM firds_options o
WHERE o.option_mic = 'XEUR'
  AND o.underlying_kind = 'single_isin'
  AND COALESCE(o.option_rca, '') <> 'GB'
  AND EXISTS (
      SELECT 1
      FROM instrument_venue_observations v
      JOIN iso_mics m ON m.mic = v.venue_mic
      WHERE v.instrument_isin = o.underlying_isin
        AND v.active_on_snapshot = 1
        AND m.is_uk_qualifying = 1
  )
GROUP BY o.option_rca, SUBSTR(o.underlying_isin, 1, 2)
ORDER BY record_count DESC, o.option_rca ASC, underlying_prefix ASC;
