# Technical notes — eurostat_pop_structure_nuts3

## Source

- Eurostat, dataflow `DEMO_R_PJANIND3` (Population structure indicators by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 1,327,452 |
| Columns | 16 |
| Years | 2014–2025 (12) |
| Geographies | 2,122 |
| Countries | 37 |
| Frequency | `A` |
| Units | 2 (`PC`, `YR`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `indic_de` × `unit`.
Key declared in `clean.validate.primary_key`: `[year, geo, indic_de, unit]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 158,552 (11.9%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,254,248 (94.5%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `unit` × `indic_de` | 1,061,992 |
| `mart_sintesi` | `year` × `country` | 434 |
| `mart_trend` | `geo` | 1,780 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
