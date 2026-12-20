# Technical notes — eurostat_demo_balance_nuts3

## Source

- Eurostat, dataflow `DEMO_R_GIND3` (Population change - Demographic balance and crude rates at regional level (NUTS 3))
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 631,314 |
| Columns | 14 |
| Years | 2000–2026 (27) |
| Geographies | 2,133 |
| Countries | 37 |
| Frequency | `A` |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `indic_de`.
Key declared in `clean.validate.primary_key`: `[year, geo, indic_de]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 140,579 (22.3%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 604,686 (95.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `indic_de` | 430,011 |
| `mart_sintesi` | `year` × `country` | 997 |
| `mart_trend` | `geo` | 1,780 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- `mart_trend` is a growth summary, not a time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
