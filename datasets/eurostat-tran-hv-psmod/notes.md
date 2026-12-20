# Technical notes — eurostat_tran_hv_psmod

## Source

- Eurostat, dataflow `TRAN_HV_PSMOD` (Modal split of passenger transport)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 5,180 |
| Columns | 16 |
| Years | 1990–2024 (35) |
| Geographies | 37 |
| Countries | 35 |
| Frequency | `A` |
| Units | 1 (`PC`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `vehicle`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, vehicle]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 797 (15.4%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 2,195 (42.4%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_modal_split` | `year` × `country` | 1,096 |
| `mart_benchmark_it` | `year` × `modo` | 105 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
