# Technical notes — eurostat_migr_resfirst

## Source

- Eurostat, dataflow `MIGR_RESFIRST` (First permits by reason, length of validity and citizenship)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 2,242,440 |
| Columns | 20 |
| Years | 2008–2025 (18) |
| Geographies | 35 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `reason` × `citizen` × `duration` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, reason, citizen, duration, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 222,400 (9.9%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 2,197,208 (98.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_permessi_primi` | `year` × `geo` × `reason` | 2,875 |
| `mart_benchmark_it` | `year` × `reason` | 72 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
