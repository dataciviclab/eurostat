# Technical notes — eurostat_soil_erosion_nuts3

## Source

- Eurostat, dataflow `AEI_PR_SOILER` (Estimated soil erosion by water by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 523,200 |
| Columns | 18 |
| Years | 2000–2023 (4) |
| Geographies | 1,635 |
| Countries | 28 |
| Frequency | `A` |
| Units | 5 (`HA`, `KM2`, `PC`, `T`, `T_HA`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `levels` × `clc18` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, levels, clc18, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 130,744 (25.0%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 523,144 (100.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `levels` × `clc18` | 318,294 |
| `mart_sintesi` | `year` × `country` | 111 |
| `mart_trend` | `geo` | 1,326 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
