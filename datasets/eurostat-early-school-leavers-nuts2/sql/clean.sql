-- clean.sql: EDAT_LFSE_16 — early school leavers by NUTS2 region, enriched.
--
-- Extra dimensions vs the base pattern: sex (M/F/T) and age (Y18-24).
-- Their labels are simple code mappings (no dedicated codelist) — kept
-- inline via CASE. freq/unit/flag come from `support:` codelists.
--
-- Contract note: `country` is derived from the 2-letter ISO prefix of the geo
-- code, but ONLY for real NUTS geographies (nuts_level in country/NUTS1/NUTS2/NUTS3).
-- Aggregated geographies get NULL so they never pollute benchmarks.
--
-- NOTE: higher value = worse (higher early leaving share, unit PC).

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
    r.freq,
    r.unit,
    r.sex,
    r.age,
    r.geo,
    r.year,
    f.label_en AS freq_label_en,
    CASE r.sex
        WHEN 'M' THEN 'Male'
        WHEN 'F' THEN 'Female'
        WHEN 'T' THEN 'Total'
    END AS sex_label_en,
    CASE r.age
        WHEN 'Y18-24' THEN 'From 18 to 24 years'
    END AS age_label_en,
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
