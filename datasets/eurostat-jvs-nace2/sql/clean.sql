-- clean.sql: JVS_Q_NACE2 — Job vacancy statistics by NACE Rev. 2.
-- Raw `year` column is "2001-Q1" — extract numeric year and quarter (pattern namq10-gdp).
-- No `unit` column: indic_em encodes the measure (JOBVAC, JOBOCC, JVR, JVRCH_Q).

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
    r.s_adj,
    r.nace_r2,
    r.sizeclas,
    r.indic_em,
    r.geo,
    CAST(SPLIT_PART(r.year, '-', 1) AS INTEGER) AS year,
    SPLIT_PART(r.year, '-', 2) AS quarter,
    f.label_en AS freq_label_en,
    g.label_en AS geo_label_en,
    g.nuts_level,
    CASE
        WHEN g.nuts_level IS NOT NULL AND g.nuts_level != '' THEN LEFT(r.geo, 2)
        ELSE NULL
    END AS country,
    CAST(r.value AS DOUBLE) AS value,
    r.flag,
    fl.label_en AS flag_desc_en
FROM raw_input r
LEFT JOIN read_parquet('{support.freq.path}') f ON r.freq = f.code
LEFT JOIN geo g ON r.geo = g.code
LEFT JOIN read_parquet('{support.flag.path}') fl ON r.flag = fl.code
WHERE r.year IS NOT NULL
  AND r.value IS NOT NULL
