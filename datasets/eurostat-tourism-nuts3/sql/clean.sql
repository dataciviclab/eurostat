-- clean.sql: TOUR_OCC_NIN2 — nights spent at tourist accommodation by NUTS3
-- region, enriched.
--
-- Extra dimensions vs the base pattern: c_resid (residency: total/foreign/
-- domestic) and nace_r2 (accommodation type), enriched with labels from
-- the support codelists.
--
-- Contract note: `country` is derived from the 2-letter ISO prefix of the
-- geo code, but ONLY for real NUTS geographies. Aggregated geographies get
-- NULL so they never pollute benchmarks.
--
-- NOTE: NR = nights spent (thousands). Slice benchmark = unit NR +
-- c_resid TOTAL + nace_r2 I551-I553 (all accommodation, all residency).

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
    r.c_resid,
    r.nace_r2,
    r.geo,
    r.year,
    f.label_en AS freq_label_en,
    u.label_en AS unit_label_en,
    c.label_en AS c_resid_label_en,
    n.label_en AS nace_r2_label_en,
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
LEFT JOIN read_parquet('{support.c_resid.path}') c ON r.c_resid = c.code
LEFT JOIN read_parquet('{support.nace_r2.path}') n ON r.nace_r2 = n.code
LEFT JOIN geo g ON r.geo = g.code
LEFT JOIN geo gp ON g.parent_code = gp.code
LEFT JOIN read_parquet('{support.flag.path}') fl ON r.flag = fl.code
