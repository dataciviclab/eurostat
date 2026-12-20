# Technical notes — eurostat_tran_r_net

## Source

- Eurostat, dataflow `TRAN_R_NET` (Transport networks length)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 140,940 |
| Columns | 16 |
| Years | 1990–2025 (36) |
| Geographies | 557 |
| Countries | 40 |
| Frequency | `A` |
| Units | 2 (`KM`, `KM_TKM2`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `tra_infr` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, tra_infr, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 68,207 (48.4%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 126,080 (89.5%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_rete` | `year` × `geo` × `tra_infr` | 64,633 |
| `mart_rete_it_regioni` | `year` × `geo` × `tra_infr` | 4,048 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
