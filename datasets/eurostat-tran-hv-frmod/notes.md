# Technical notes — eurostat_tran_hv_frmod

## Source

- Eurostat, dataflow `TRAN_HV_FRMOD` (Modal split of freight transport)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 2,480 |
| Columns | 16 |
| Years | 2005–2024 (20) |
| Geographies | 31 |
| Countries | 30 |
| Frequency | `A` |
| Units | 1 (`PC`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `tra_mode`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, tra_mode]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 335 (13.5%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,905 (76.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_modal_split_merci` | `year` × `country` | 594 |
| `mart_benchmark_it` | `year` × `modo` | 40 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
