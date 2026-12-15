-- clean.sql: enrich raw data with codelist labels and derived columns.
--
-- The raw input already has: freq, unit, geo, year, value, flag
-- (or more dimensions: freq, ..., geo, year, value, flag).
-- Here we enrich with codelist labels.
--
-- Tutte le codelist vengono da `support:` (type codelist, materializzate dal
-- toolkit via SdmxSource.fetch_codelist — vedi dataset.yml), GEO inclusa.
-- `LEVEL` è l'annotazione NUTS della codelist ESTAT (0=country, 1/2/3=NUTS1/2/3,
-- AGG=aggregato); `parent_code` si deriva troncando l'ultimo carattere del
-- codice NUTS. Non serve più `codelists/geo.csv` con path relativo hardcoded.
--
-- Contract note: `country` is derived from the 2-letter ISO prefix of the geo
-- code, but ONLY for real NUTS geographies (nuts_level in country/NUTS1/NUTS2/NUTS3).
-- Aggregated geographies (EU, EA, G20, ACP, ...) get NULL so they never pollute
-- country-level benchmarks.

WITH geo AS (
    SELECT
        code,
        label_en,
        CASE
            WHEN "IS_STANDARD_CODE" = 'O' THEN NULL
            WHEN "LEVEL" = '0' THEN 'country'
            WHEN "LEVEL" = '1' THEN 'NUTS1'
            WHEN "LEVEL" = '2' THEN 'NUTS2'
            WHEN "LEVEL" = '3' THEN 'NUTS3'
            ELSE NULL
        END AS nuts_level,
        CASE
            WHEN "IS_STANDARD_CODE" = 'O' THEN NULL
            WHEN "LEVEL" IN ('1', '2', '3') THEN LEFT(code, LENGTH(code) - 1)
            ELSE NULL
        END AS parent_code
    FROM read_parquet('{support.geo.path}')
)

SELECT
    r.freq, r.unit, r.geo, r.year,
    f.label_en AS freq_label_en,
    u.label_en AS unit_label_en,
    g.label_en AS geo_label_en,
    g.nuts_level,
    -- Derived country: ISO2 prefix for real geographies only
    CASE
        WHEN g.nuts_level IS NOT NULL AND g.nuts_level != '' THEN LEFT(r.geo, 2)
        ELSE NULL
    END AS country,
    g.parent_code AS nuts_parent_code,
    gp.label_en AS nuts_parent_label_en,
    r.value,
    r.flag,
    fl.label_en AS flag_desc_en
FROM raw_input r
LEFT JOIN read_parquet('{support.freq.path}') f ON r.freq = f.code
LEFT JOIN read_parquet('{support.unit.path}') u ON r.unit = u.code
LEFT JOIN geo g ON r.geo = g.code
LEFT JOIN geo gp ON g.parent_code = gp.code
LEFT JOIN read_parquet('{support.flag.path}') fl ON r.flag = fl.code
