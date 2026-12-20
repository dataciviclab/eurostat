# Technical notes — eurostat_road_freight_nuts3

## Source

- Eurostat, dataflow `ROAD_GO_NA_RU3G` (National road freight transport by region of unloading (NUTS 3) and type of goods)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 819,252 |
| Columns | 16 |
| Years | 2008–2025 (18) |
| Geographies | 2,252 |
| Countries | 30 |
| Frequency | `A` |
| Units | 1 (`THS_T`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `nst07` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, nst07, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 445,678 (54.4%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 723,717 (88.3%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `nst07` × `unit` | 294,404 |
| `mart_sintesi` | `year` × `country` | 493 |
| `mart_trend` | `geo` | 1,209 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
