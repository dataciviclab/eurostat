# Technical notes — eurostat_tran_r_vehst

## Source

- Eurostat, dataflow `TRAN_R_VEHST` (Road vehicle stock)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 195,804 |
| Columns | 16 |
| Years | 1990–2025 (36) |
| Geographies | 522 |
| Countries | 39 |
| Frequency | `A` |
| Units | 2 (`NR`, `P_THAB`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `vehicle` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, vehicle, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 53,139 (27.1%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 189,097 (96.6%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_parco` | `year` × `geo` × `vehicle` | 114,554 |
| `mart_auto_per_1000` | `year` × `geo` | 13,370 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
