# Technical notes — eurostat_demo_r_fagec3_nuts3

## Source

- Eurostat, dataflow `DEMO_R_FAGEC3` (Live births by age group of the mothers and NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 322,968 |
| Columns | 16 |
| Years | 2013–2024 (12) |
| Geographies | 2,142 |
| Countries | 38 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `age` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, age, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 52,521 (16.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 321,118 (99.4%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `age` | 248,494 |
| `mart_sintesi` | `year` × `country` | 426 |
| `mart_trend` | `geo` | 1,796 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
