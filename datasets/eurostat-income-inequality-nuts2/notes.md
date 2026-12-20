# Technical notes — eurostat_income_inequality_nuts2

## Source

- Eurostat, dataflow `ILC_DI11_R` (Income inequality S80/S20 by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 8,602 |
| Columns | 14 |
| Years | 2003–2025 (23) |
| Geographies | 374 |
| Countries | 38 |
| Frequency | `A` |
| Units | 1 (`INX`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 4,108 (47.8%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 8,294 (96.4%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` | 4,305 |
| `mart_sintesi` | `year` × `country` | 723 |
| `mart_trend` | `geo` | 353 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
