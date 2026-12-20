# Technical notes — eurostat_early_school_leavers_nuts2

## Source

- Eurostat, dataflow `EDAT_LFSE_16` (Early leavers from education and training by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 39,936 |
| Columns | 18 |
| Years | 2000–2025 (26) |
| Geographies | 512 |
| Countries | 36 |
| Frequency | `A` |
| Units | 1 (`PC`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `sex` × `age`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, sex, age]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 11,698 (29.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 25,980 (65.1%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `sex` × `age` | 25,001 |
| `mart_sintesi` | `year` × `country` | 849 |
| `mart_trend` | `geo` | 433 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
