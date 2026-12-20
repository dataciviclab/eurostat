# Technical notes — eurostat_migr_eirtn

## Source

- Eurostat, dataflow `MIGR_EIRTN` (Third country nationals returned following an order to leave - annual data)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 213,552 |
| Columns | 22 |
| Years | 2008–2025 (18) |
| Geographies | 34 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `citizen` × `c_dest` × `age` × `sex` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, citizen, c_dest, age, sex, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 30,670 (14.4%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 211,824 (99.2%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_rimpatri` | `year` × `geo` × `c_dest` | 1,091 |
| `mart_benchmark_it` | `year` | 18 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
