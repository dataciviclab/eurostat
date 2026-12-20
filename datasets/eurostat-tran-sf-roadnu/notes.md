# Technical notes — eurostat_tran_sf_roadnu

## Source

- Eurostat, dataflow `TRAN_SF_ROADNU` (Road accidents by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 111,280 |
| Columns | 14 |
| Years | 1999–2024 (26) |
| Geographies | 2,390 |
| Countries | 34 |
| Frequency | `A` |
| Units | 2 (`NR`, `P_MHAB`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 57,572 (51.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 111,280 (100.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` | 39,318 |
| `mart_sintesi` | `year` × `country` | 835 |
| `mart_trend` | `geo` | 1,558 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
