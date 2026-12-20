# Technical notes — eurostat_migr_pop1ctz

## Source

- Eurostat, dataflow `MIGR_POP1CTZ` (Population on 1 January by age group, sex and citizenship)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 236,208 |
| Columns | 20 |
| Years | 1998–2025 (28) |
| Geographies | 45 |
| Countries | 44 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `citizen` × `age` × `unit` × `sex`.
Key declared in `clean.validate.primary_key`: `[year, geo, citizen, age, unit, sex]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 102,995 (43.6%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 230,819 (97.7%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_popolazione_straniera` | `year` × `geo` | 880 |
| `mart_popolazione_cittadinanza` | `year` × `geo` × `citizen` | 112,755 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
