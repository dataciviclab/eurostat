# Technical notes — eurostat_migr_resvalid

## Source

- Eurostat, dataflow `MIGR_RESVALID` (All valid permits by reason, length of validity and citizenship on 31 December)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 2,967,552 |
| Columns | 20 |
| Years | 2008–2025 (18) |
| Geographies | 35 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PER`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `duration` × `reason` × `unit` × `citizen`.
Key declared in `clean.validate.primary_key`: `[year, geo, duration, reason, unit, citizen]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 1,305,588 (44.0%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 2,885,323 (97.2%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_permessi_validi` | `year` × `geo` × `reason` | 3,657 |
| `mart_benchmark_it` | `year` × `reason` | 104 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
