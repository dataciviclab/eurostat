# Technical notes — eurostat_migr_emi1ctz

## Source

- Eurostat, dataflow `MIGR_EMI1CTZ` (Emigration by age group, sex and citizenship)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 246,321 |
| Columns | 22 |
| Years | 1998–2024 (27) |
| Geographies | 47 |
| Countries | 46 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `citizen` × `agedef` × `age` × `unit` × `sex`.
Key declared in `clean.validate.primary_key`: `[year, geo, citizen, agedef, age, unit, sex]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 112,305 (45.6%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 238,452 (96.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_emigrazioni` | `year` × `geo` × `citizen` | 114,810 |
| `mart_benchmark_it` | `year` | 27 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
