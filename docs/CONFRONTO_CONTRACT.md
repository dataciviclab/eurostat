# Contratto di confronto Eurostat

Stato: v1 (pilota) · Dataset: `eurostat_confronto` · Grano: regionale (NUTS)

## A cosa serve

Eurostat ha 51 dataset e 136 mart, ma nessuna superficie unica: chi confronta
regioni deve conoscere schema e colonne di ogni dataset. Questo compose unisce
i dataset che condividono lo **schema core** di `mart_geo_benchmark` in una
tabella sola, con una chiave dichiarata.

**Pilota**: i 10 dataset con schema core identico (17 colonne, nessuna
dimensione extra). I **25 dataset restanti** hanno 1-6 dimensioni aggiuntive
(`age`, `sex`, `nace_r2`, `iccs`, …) — 22 schemi distinti — e useranno
`dettaglio`.

## Schema canonico — `mart_confronto_geo`

| Colonna | Tipo | Regola |
|---|---|---|
| `anno` | BIGINT | anno di osservazione |
| `geo` | VARCHAR | codice geografico della fonte (`IT`, `ITC4`, `ITC41`) |
| `livello` | VARCHAR | `country` / `NUTS1` / `NUTS2` / `NUTS3` |
| `ref_area_paese` | VARCHAR | paese ISO2 derivato dalla fonte; NULL sugli aggregati |
| `territorio` | VARCHAR | label della geografia (inglese, come la fonte) |
| `indicatore` | VARCHAR | slug del Lab (vedi elenco) |
| `indicatore_label` | VARCHAR | |
| `dettaglio` | VARCHAR | dimensione extra della fonte; NULL nel pilota |
| `dettaglio_label` | VARCHAR | |
| `unita` | VARCHAR | codice unità Eurostat, **non convertito** (`EUR_HAB`, `P_HTHAB`, `MIO_EUR`, …) |
| `unita_label` | VARCHAR | |
| `valore` | DOUBLE | |
| `obs_status` | VARCHAR | flag Eurostat (`p` provvisorio, `b` break, `e` stima, `d` definizione diversa, `u` bassa affidabilità, `n` non significativo) |
| `aggregato` | BOOLEAN | `true` se la geografia non è reale (nessun paese) |
| `media_ue` | DOUBLE | media UE **calcolata sul livello** (vedi regola 2) |
| `media_paese` | DOUBLE | media delle regioni del paese |
| `percentile_ue` | DOUBLE | posizione nel livello (0-1) |
| `rank_nazionale` | INTEGER | posizione nel paese |
| `distanza_media_ue_pct` | DOUBLE | distanza percentuale dalla media UE del livello |
| `fonte_dataset` | VARCHAR | dataset Eurostat di origine |

Chiave: `(anno, geo, indicatore, dettaglio, unita)`.

## Regole

1. **Il livello è un dato, non un'inferenza.** `livello` viene da `nuts_level`
   della fonte: una tabella può contenere `country`, `NUTS1`, `NUTS2` e `NUTS3`
   insieme. Il consumatore filtra; il compose non sceglie.
2. **Il benchmark è calcolato sul livello, come media non ponderata.** In
   `mart_geo_benchmark` `media_ue` è `AVG(value)` sulle righe UE27 **allo stesso
   anno, livello e unità** — non un aggregato ponderato per popolazione. Per
   questo cambia con il livello: PIL 2022 per abitante, media UE 37.700 a
   livello paese, 35.686 a NUTS1, 34.177 a NUTS2, 34.045 a NUTS3. **Non si
   confrontano distanze tra livelli diversi.**
3. **Il benchmark esiste solo sull'unità di normalizzazione.** In ogni dataset
   una sola unità ha le colonne benchmark valorizzate: `EUR_HAB` per il PIL,
   `P_HTHAB` per medici e posti letto, `P_MHAB` per gli incidenti, `PC` per la
   povertà, `PC_EMP` per l'occupazione culturale, `PER_KM2` per la densità,
   `INX` per la disuguaglianza. Sul PIL sono 41.324 righe su 296.147. Fuori da
   quell'unità le colonne sono NULL: non è un dato mancante, è un non
   applicabile.
4. **Nessuna conversione di unità.** La scala è nel codice (`MIO_EUR` =
   milioni, `EUR_HAB` = euro per abitante). Convertire è compito del consumer.
5. **`aggregato` = nessun paese.** `true` quando `ref_area_paese` è NULL: le
   geografie non reali (EU27, EA, …) non devono entrare nei confronti tra
   paesi. Nel pilota non ce ne sono: le 10 tabelle coprono solo geografie reali.
6. **I codici NUTS sono quelli pubblicati nell'anno.** Le revisioni NUTS
   cambiano i codici (es. 14 codici NUTS2 del 2013 assenti nel 2019 in
   `hospital_beds`), e l'ultimo anno può essere parziale (`gdp_nuts3` 2024:
   536 NUTS3 contro 1.307 del 2023). Un confronto cross-year richiede la
   corrispondenza NUTS: il compose non la inventa.
7. **Gli input sono i mart pubblicati.** Il compose legge `mart_geo_benchmark`
   da GCS via `support type: external`, non i clean locali: con 51 dataset un
   compose che dipendesse dai clean obbligherebbe a un run completo. Trade-off
   dichiarato: legge l'ultima istantanea pubblicata e si riallinea al run
   successivo.

## Indicatori del pilota

| `indicatore` | Dataset | Unità benchmark |
|---|---|---|
| `pil_regionale` | `eurostat-gdp-nuts3` | `EUR_HAB` |
| `occupazione_culturale` | `eurostat-cultural-employment-nuts2` | `PC_EMP` |
| `poverta_energetica` | `eurostat-energy-poverty-nuts2` | `PC` |
| `posti_letto_ospedalieri` | `eurostat-hospital-beds-nuts2` | `P_HTHAB` |
| `disuguaglianza_reddito` | `eurostat-income-inequality-nuts2` | `INX` |
| `posti_letto_lungodegenza` | `eurostat-ltc-beds` | `P_HTHAB` |
| `medici` | `eurostat-physicians-nuts2` | `P_HTHAB` |
| `densita_popolazione` | `eurostat-pop-density-nuts3` | `PER_KM2` |
| `rischio_poverta` | `eurostat-poverty-risk-nuts2` | `PC` |
| `incidenti_stradali` | `eurostat-tran-sf-roadnu` | `P_MHAB` |

## Estendere ai 25 dataset restanti

1. Aggiungere il ramo al `UNION ALL` con `dettaglio` = dimensione extra.
2. Per più dimensioni insieme, **chiave composta** (`age|sex`,
   `nace_r2|wstatus`): niente slug inventati.
3. Verificare l'unicità della chiave sul mart risultante.
4. `make check && make test` + run del compose.

## Verifica

```bash
make check          # preflight di dataset e compose
make run-compose    # costruisce il compose dai mart pubblicati
make test           # include il gate semantico del confronto
```
