# Technical notes — eurostat_migr_asylum_dec

## Source

- Eurostat, dataflow `MIGR_ASYDCFSTA` (First instance decisions on applications by citizenship, age and sex)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 756,432 |
| Columns | 22 |
| Years | 2008–2025 (18) |
| Geographies | 34 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `citizen` × `sex` × `age` × `decision`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, citizen, sex, age, decision]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 65,721 (8.7%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 718,528 (95.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_decisioni_asilo` | `year` × `geo` × `decision` | 3,353 |
| `mart_decisioni_asilo_cittadinanza` | `year` × `geo` × `citizen` | 116,813 |
| `mart_benchmark_it` | `year` | 18 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
