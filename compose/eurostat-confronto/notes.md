# Technical notes — eurostat_confronto

## Source and architecture

Mart-only compose that builds a regional comparison surface from 10 published
Eurostat marts (`support: type: external`, `layer: mart`, table
`mart_geo_benchmark`): GDP, cultural employment, energy poverty, hospital
beds, income inequality, long-term care beds, physicians, population density,
poverty risk and road accidents.

The compose reads the **published** marts (not local cleans) so it can run on
its own in the selective pipeline; it may lag the latest complete run by one
cycle and realigns on the next run.

Contract: `docs/CONFRONTO_CONTRACT.md`.

## Grain and key

One row = `anno × geo × indicatore × dettaglio × unita`.

Key declared in `mart.validate.table_rules.mart_confronto_geo.primary_key`:
`[anno, geo, indicatore, dettaglio, unita]`.

`dettaglio` is `NULL` in this v1; it is part of the key for future variants
with extra dimensions (`age`, `sex`, `nace_r2`, …).

## Mart

| Table | Grain | Rows |
|---|---|---:|
| `mart_confronto_geo` | anno × geo × indicatore × dettaglio × unita | 432,867 |

## Quirks

- `livello` is the source `nuts_level` (`country` / `NUTS1` / `NUTS2` /
  `NUTS3`): the table mixes levels by design, the consumer filters.
- `aggregato` is true when `ref_area_paese` is NULL (non-real geographies such
  as EU27).
- Benchmark columns (`media_ue`, `media_paese`, `percentile_ue`,
  `rank_nazionale`, `distanza_media_ue_pct`) are populated only for the
  normalisation unit of each source dataset: always read them together with
  `unita`.
- No unit conversion is applied: values stay in the source unit and currency.
