# Technical notes — eurostat_pop_density_nuts3

## Source

- Eurostat, dataflow `DEMO_R_D3DENS` (Population density by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 73,010 |
| Columns | 14 |
| Years | 1990–2024 (35) |
| Geographies | 2,086 |
| Countries | 37 |
| Frequency | `A` |
| Units | 1 (`PER_KM2`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 16,101 (22.1%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 68,297 (93.5%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` | 48,698 |
| `mart_sintesi` | `year` × `country` | 1,193 |
| `mart_trend` | `geo` | 1,743 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
