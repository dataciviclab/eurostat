# Technical notes — eurostat_nrg_chddr2_a_nuts3

## Source

- Eurostat, dataflow `NRG_CHDDR2_A` (Cooling and heating degree days by NUTS 3 region - annual data)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 165,600 |
| Columns | 16 |
| Years | 1980–2025 (46) |
| Geographies | 1,800 |
| Countries | 30 |
| Frequency | `A` |
| Units | 1 (`NR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `indic_nrg`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, indic_nrg]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 0 (0.0%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 165,600 (100.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `indic_nrg` | 144,072 |
| `mart_sintesi` | `year` × `country` | 1,380 |
| `mart_trend` | `geo` | 1,566 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
