# Technical notes — eurostat_rd_expenditure_nuts2

## Source

- Eurostat, dataflow `RD_E_GERDREG` (GERD by sector of performance and NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 931,592 |
| Columns | 16 |
| Years | 1980–2025 (46) |
| Geographies | 634 |
| Countries | 43 |
| Frequency | `A` |
| Units | 7 (`EUR_HAB`, `MIO_EUR`, `MIO_NAC`, `MIO_PPS`, `MIO_PPS_KP05`, `PC_GDP`, `PPS_HAB_KP05`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `sectperf` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, sectperf, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 622,317 (66.8%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 893,987 (96.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `sectperf` | 244,823 |
| `mart_sintesi` | `year` × `country` | 1,430 |
| `mart_trend` | `geo` | 448 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
