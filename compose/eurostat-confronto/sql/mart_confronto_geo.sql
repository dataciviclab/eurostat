-- mart_confronto_geo.sql — superficie di confronto Eurostat, grain regionale
--
-- Contratto: docs/CONFRONTO_CONTRACT.md
-- Chiave: (anno, geo, indicatore, dettaglio, unita).
--
-- Pilota sui 10 dataset con lo schema core identico di `mart_geo_benchmark`
-- (17 colonne, nessuna dimensione extra): la UNION e' quindi diretta.
-- `dettaglio` resta NULL in questa v1 ed entra nella chiave perche' le
-- varianti con dimensioni extra (age, sex, nace_r2, ...) lo useranno.
--
-- Regole:
--   * `livello` e' il nuts_level della fonte (country / NUTS1 / NUTS2 / NUTS3):
--     la tabella mescola i livelli per costruzione, il consumatore filtra.
--   * `aggregato` = country NULL (le geografie non reali, es. EU27, non hanno
--     paese: la clean Eurostat lo garantisce).
--   * le colonne benchmark (media_ue, percentile_ue, ...) sono valorizzate
--     solo sull'unita' di normalizzazione di ciascun dataset: non sono
--     universali e vanno lette con `unita`.
--   * nessuna conversione di unita'.

WITH
gdp AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'pil_regionale' AS indicatore,
        'PIL regionale' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_gdp_nuts3' AS fonte_dataset
    FROM read_parquet('{support.gdp.path}')
),
cultura AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'occupazione_culturale' AS indicatore,
        'Occupazione culturale' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_cultural_employment_nuts2' AS fonte_dataset
    FROM read_parquet('{support.cultura.path}')
),
energia AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'poverta_energetica' AS indicatore,
        'Povertà energetica' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_energy_poverty_nuts2' AS fonte_dataset
    FROM read_parquet('{support.energia.path}')
),
ospedali AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'posti_letto_ospedalieri' AS indicatore,
        'Posti letto ospedalieri' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_hospital_beds_nuts2' AS fonte_dataset
    FROM read_parquet('{support.ospedali.path}')
),
disuguaglianza AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'disuguaglianza_reddito' AS indicatore,
        'Disuguaglianza di reddito (S80/S20)' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_income_inequality_nuts2' AS fonte_dataset
    FROM read_parquet('{support.disuguaglianza.path}')
),
lungodegenza AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'posti_letto_lungodegenza' AS indicatore,
        'Posti letto di lungodegenza' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_ltc_beds' AS fonte_dataset
    FROM read_parquet('{support.lungodegenza.path}')
),
medici AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'medici' AS indicatore,
        'Medici' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_physicians_nuts2' AS fonte_dataset
    FROM read_parquet('{support.medici.path}')
),
densita AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'densita_popolazione' AS indicatore,
        'Densità di popolazione' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_pop_density_nuts3' AS fonte_dataset
    FROM read_parquet('{support.densita.path}')
),
poverta AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'rischio_poverta' AS indicatore,
        'Rischio di povertà' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_poverty_risk_nuts2' AS fonte_dataset
    FROM read_parquet('{support.poverta.path}')
),
incidenti AS (
    SELECT
        year AS anno,
        geo,
        nuts_level AS livello,
        country AS ref_area_paese,
        geo_label_en AS territorio,
        'incidenti_stradali' AS indicatore,
        'Incidenti stradali' AS indicatore_label,
        CAST(NULL AS VARCHAR) AS dettaglio,
        CAST(NULL AS VARCHAR) AS dettaglio_label,
        unit AS unita,
        unit_label_en AS unita_label,
        value AS valore,
        flag AS obs_status,
        (country IS NULL) AS aggregato,
        media_eu_value AS media_ue,
        media_paese_value AS media_paese,
        percentile_eu AS percentile_ue,
        rank_nazionale,
        distanza_media_eu_pct AS distanza_media_ue_pct,
        'eurostat_tran_sf_roadnu' AS fonte_dataset
    FROM read_parquet('{support.incidenti.path}')
),

unione AS (
    SELECT * FROM gdp
    UNION ALL
    SELECT * FROM cultura
    UNION ALL
    SELECT * FROM energia
    UNION ALL
    SELECT * FROM ospedali
    UNION ALL
    SELECT * FROM disuguaglianza
    UNION ALL
    SELECT * FROM lungodegenza
    UNION ALL
    SELECT * FROM medici
    UNION ALL
    SELECT * FROM densita
    UNION ALL
    SELECT * FROM poverta
    UNION ALL
    SELECT * FROM incidenti
)

SELECT
    u.anno,
    u.geo,
    u.livello,
    u.ref_area_paese,
    u.territorio,
    u.indicatore,
    u.indicatore_label,
    u.dettaglio,
    u.dettaglio_label,
    u.unita,
    u.unita_label,
    u.valore,
    u.obs_status,
    u.aggregato,
    u.media_ue,
    u.media_paese,
    u.percentile_ue,
    u.rank_nazionale,
    u.distanza_media_ue_pct,
    u.fonte_dataset
FROM unione AS u
ORDER BY u.indicatore, u.anno, u.geo, u.unita
