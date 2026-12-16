-- clean.sql: enrich GFCF raw data with codelist labels and derived columns.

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
    r.freq, r.sector, r.currency, r.nace_r2, r.geo, r.year,
    f.label_en AS freq_label_en,
    n.label_en AS nace_r2_label_en,
    g.label_en AS geo_label_en,
    g.nuts_level,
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
LEFT JOIN read_csv('{support.nace_r2.path}', auto_detect=true, delim=',', header=true) n ON r.nace_r2 = n.code
LEFT JOIN geo g ON r.geo = g.code
LEFT JOIN geo gp ON g.parent_code = gp.code
LEFT JOIN read_parquet('{support.flag.path}') fl ON r.flag = fl.code
