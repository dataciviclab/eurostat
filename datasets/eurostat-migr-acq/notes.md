# Technical notes — eurostat_migr_acq

## Source

- Eurostat, dataflow `MIGR_ACQ` (Acquisition of citizenship by age group, sex and former citizenship)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 297,972 |
| Columns | 22 |
| Years | 1998–2024 (27) |
| Geographies | 43 |
| Countries | 40 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `citizen` × `agedef` × `age` × `unit` × `sex`.
Key declared in `clean.validate.primary_key`: `[year, geo, citizen, agedef, age, unit, sex]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 130,361 (43.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 293,183 (98.4%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_cittadinanze_acquisite` | `year` × `geo` × `citizen` | 144,447 |
| `mart_benchmark_it` | `year` | 27 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
