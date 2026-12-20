# Technical notes — eurostat_employment_sex_age_nuts2

## Source

- Eurostat, dataflow `LFST_R_LFE2EMPRT` (Employment rate by sex, age and NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 497,664 |
| Columns | 18 |
| Years | 1999–2025 (27) |
| Geographies | 512 |
| Countries | 36 |
| Frequency | `A` |
| Units | 1 (`PC`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `sex` × `unit` × `age`.
Key declared in `clean.validate.primary_key`: `[year, geo, sex, unit, age]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 75,989 (15.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 402,274 (80.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `sex` × `age` | 373,922 |
| `mart_sintesi` | `year` × `country` | 899 |
| `mart_trend` | `geo` | 437 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
