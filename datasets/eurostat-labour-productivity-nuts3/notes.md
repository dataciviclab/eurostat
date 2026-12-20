# Technical notes — eurostat_labour_productivity_nuts3

## Source

- Eurostat, dataflow `NAMA_10R_3NLP` (Nominal Labour productivity by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 121,725 |
| Columns | 16 |
| Years | 2000–2024 (25) |
| Geographies | 1,623 |
| Countries | 30 |
| Frequency | `A` |
| Units | 3 (`EUR`, `NAC`, `PC_EU27_2020_MEUR_CP`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `na_item` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, na_item, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 3,801 (3.1%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 113,070 (92.9%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `na_item` | 117,849 |
| `mart_sintesi` | `year` × `country` | 738 |
| `mart_trend` | `geo` | 1,622 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
