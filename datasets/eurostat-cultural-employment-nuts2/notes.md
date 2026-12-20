# Technical notes — eurostat_cultural_employment_nuts2

## Source

- Eurostat, dataflow `CULT_EMP_REG` (Cultural employment by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 10,010 |
| Columns | 14 |
| Years | 2014–2024 (11) |
| Geographies | 455 |
| Countries | 34 |
| Frequency | `A` |
| Units | 2 (`PC_EMP`, `THS_PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 1,272 (12.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 8,122 (81.1%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` | 8,004 |
| `mart_sintesi` | `year` × `country` | 363 |
| `mart_trend` | `geo` | 387 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
