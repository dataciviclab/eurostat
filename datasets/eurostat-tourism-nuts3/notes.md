# Technical notes — eurostat_tourism_nuts3

## Source

- Eurostat, dataflow `TOUR_OCC_NIN2` (Nights spent at tourist accommodation establishments by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 1,206,432 |
| Columns | 18 |
| Years | 1990–2025 (36) |
| Geographies | 1,868 |
| Countries | 37 |
| Frequency | `A` |
| Units | 5 (`NR`, `PCH_PRE`, `PC_TOT`, `P_KM2`, `P_THAB`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `c_resid` × `unit` × `nace_r2`.
Key declared in `clean.validate.primary_key`: `[year, geo, c_resid, unit, nace_r2]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 781,425 (64.8%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,190,995 (98.7%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `c_resid` × `nace_r2` | 369,654 |
| `mart_sintesi` | `year` × `country` | 1,179 |
| `mart_trend` | `geo` | 1,702 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
