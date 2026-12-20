# Technical notes — eurostat_demo_r_magec3_nuts3

## Source

- Eurostat, dataflow `DEMO_R_MAGEC3` (Deaths by age group, sex and NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 1,618,596 |
| Columns | 18 |
| Years | 2013–2024 (12) |
| Geographies | 2,141 |
| Countries | 37 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `sex` × `unit` × `age`.
Key declared in `clean.validate.primary_key`: `[year, geo, sex, unit, age]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 263,312 (16.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,594,236 (98.5%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `sex` × `age` | 1,223,765 |
| `mart_sintesi` | `year` × `country` | 423 |
| `mart_trend` | `geo` | 1,795 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
