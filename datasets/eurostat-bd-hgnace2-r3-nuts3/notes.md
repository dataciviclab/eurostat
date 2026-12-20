# Technical notes — eurostat_bd_hgnace2_r3_nuts3

## Source

- Eurostat, dataflow `BD_HGNACE2_R3` (Business demography and high growth enterprise by NACE Rev. 2 and NUTS 3 region (2008-2020))
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 4,391,569 |
| Columns | 16 |
| Years | 2008–2020 (13) |
| Geographies | 1,250 |
| Countries | 21 |
| Frequency | `A` |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `indic_sb` × `nace_r2`.
Key declared in `clean.validate.primary_key`: `[year, geo, indic_sb, nace_r2]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 1,763,054 (40.1%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 4,253,185 (96.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `indic_sb` × `nace_r2` | 2,178,993 |
| `mart_sintesi` | `year` × `country` | 175 |
| `mart_trend` | `geo` | 941 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
