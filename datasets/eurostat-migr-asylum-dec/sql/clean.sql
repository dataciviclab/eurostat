-- clean.sql: MIGR_ASYDCFSTA — decisioni di primo grado sulle domande di
-- protezione internazionale.
--
-- Dimensions: freq, unit (PER), citizen (cittadinanza del richiedente), sex,
-- age, decision (TOTAL/POS/POS_RFG/POS_HUM/POS_SPROT/NEG), geo.
--
-- Contract note: `country` derivato dal prefisso ISO2 del codice geo, ma SOLO
-- per geografie reali (nuts_level valorizzato). Gli aggregati restano a NULL.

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
    r.citizen,
    r.sex,
    r.age,
    r.decision,
    r.geo,
    CAST(r.year AS INTEGER) AS year,
    f.label_en AS freq_label_en,
    u.label_en AS unit_label_en,
    ci.label_en AS citizen_label_en,
    s.label_en AS sex_label_en,
    a.label_en AS age_label_en,
    d.label_en AS decision_label_en,
    g.label_en AS geo_label_en,
    g.nuts_level,
    CASE
        WHEN g.nuts_level IS NOT NULL AND g.nuts_level != '' THEN LEFT(r.geo, 2)
        ELSE NULL
    END AS country,
    g.parent_code AS nuts_parent_code,
    gp.label_en AS nuts_parent_label_en,
    CAST(r.value AS DOUBLE) AS value,
    r.flag,
    fl.label_en AS flag_desc_en
FROM raw_input r
LEFT JOIN read_parquet('{support.freq.path}') f ON r.freq = f.code
LEFT JOIN read_parquet('{support.unit.path}') u ON r.unit = u.code
LEFT JOIN read_parquet('{support.citizen.path}') ci ON r.citizen = ci.code
LEFT JOIN read_parquet('{support.sex.path}') s ON r.sex = s.code
LEFT JOIN read_parquet('{support.age.path}') a ON r.age = a.code
LEFT JOIN read_parquet('{support.decision.path}') d ON r.decision = d.code
LEFT JOIN geo g ON r.geo = g.code
LEFT JOIN geo gp ON g.parent_code = gp.code
LEFT JOIN read_parquet('{support.flag.path}') fl ON r.flag = fl.code
