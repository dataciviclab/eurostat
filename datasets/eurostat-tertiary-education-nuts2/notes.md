# Technical notes — eurostat_tertiary_education_nuts2

## Source

- Eurostat, dataflow `TGS00109` (Tertiary educational attainment by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 12,276 |
| Columns | 20 |
| Years | 2014–2025 (12) |
| Geographies | 341 |
| Countries | 34 |
| Frequency | `A` |
| Units | 1 (`PC`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `isced11` × `age` × `sex`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, isced11, age, sex]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 1,190 (9.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 9,810 (79.9%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `isced11` × `age` × `sex` | 10,243 |
| `mart_sintesi` | `year` × `country` | 408 |
| `mart_trend` | `geo` | 290 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
