# Technical notes — eurostat_physicians_nuts2

## Source

- Eurostat, dataflow `HLTH_RS_PHYSREG` (Physicians by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 28,182 |
| Columns | 14 |
| Years | 1993–2025 (33) |
| Geographies | 285 |
| Countries | 34 |
| Frequency | `A` |
| Units | 3 (`HAB_P`, `NR`, `P_HTHAB`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 15,153 (53.8%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 24,043 (85.3%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` | 12,822 |
| `mart_sintesi` | `year` × `country` | 904 |
| `mart_trend` | `geo` | 281 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
