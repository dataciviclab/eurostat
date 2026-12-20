# Technical notes — eurostat_emp_nuts3

## Source

- Eurostat, dataflow `NAMA_10R_3EMPERS` (Employment by NUTS 3 region, NACE sector and working status)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 1,541,975 |
| Columns | 18 |
| Years | 2000–2024 (25) |
| Geographies | 1,630 |
| Countries | 31 |
| Frequency | `A` |
| Units | 1 (`THS`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `wstatus` × `nace_r2`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, wstatus, nace_r2]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 56,360 (3.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,461,896 (94.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `wstatus` × `nace_r2` | 1,484,490 |
| `mart_sintesi` | `year` × `country` | 738 |
| `mart_trend` | `geo` | 1,628 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
