# Technical notes — eurostat_gfcf_nuts2

## Source

- Eurostat, dataflow `NAMA_10R_2GFCF` (Economy / Investment)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 311,800 |
| Columns | 16 |
| Years | 2000–2024 (25) |
| Geographies | 411 |
| Countries | 31 |
| Frequency | `A` |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `sector` × `currency` × `nace_r2`.
Key declared in `clean.validate.primary_key`: `[year, geo, sector, currency, nace_r2]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 21,478 (6.9%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 264,676 (84.9%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` | 10,275 |
| `mart_sintesi` | `year` × `country` | 775 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
