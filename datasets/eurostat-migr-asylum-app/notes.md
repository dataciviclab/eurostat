# Technical notes — eurostat_migr_asylum_app

## Source

- Eurostat, dataflow `MIGR_ASYAPPCTZA` (Asylum applicants by type of applicant, citizenship, age and sex)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 374,508 |
| Columns | 22 |
| Years | 2008–2025 (18) |
| Geographies | 34 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `citizen` × `applicant` × `sex` × `unit` × `age`.
Key declared in `clean.validate.primary_key`: `[year, geo, citizen, applicant, sex, unit, age]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 113,423 (30.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 372,242 (99.4%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_domande_asilo` | `year` × `geo` × `applicant` | 1,279 |
| `mart_domande_asilo_cittadinanza` | `year` × `geo` × `citizen` | 115,317 |
| `mart_benchmark_it` | `year` | 18 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
