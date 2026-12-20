# Technical notes — eurostat_jvs_nace2

## Source

- Eurostat, dataflow `JVS_Q_NACE2` (Job vacancy statistics by NACE Rev. 2 activity)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 724,260 |
| Columns | 15 |
| Years | 2001–2025 (25) |
| Geographies | 36 |
| Countries | 33 |
| Frequency | `Q` |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `quarter` × `geo` × `s_adj` × `nace_r2` × `sizeclas` × `indic_em`.
Key declared in `clean.validate.primary_key`: `[year, quarter, geo, s_adj, nace_r2, sizeclas, indic_em]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`Q`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 0 (0.0%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 638,670 (88.2%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_quarterly` | `year` × `quarter` × `geo` × `nace_r2` × `s_adj` × `sizeclas` × `indic_em` | 442,851 |
| `mart_italia` | `year` × `quarter` | 40 |
| `mart_confronto` | `year` × `quarter` × `geo` | 810 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
