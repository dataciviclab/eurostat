# Technical notes — eurostat_internet_access_nace_nuts2

## Source

- Eurostat, dataflow `ISOC_R_CI_IN_EN2` (Digital / Enterprise internet access)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 27,807 |
| Columns | 20 |
| Years | 2023–2025 (3) |
| Geographies | 179 |
| Countries | 33 |
| Frequency | `A` |
| Units | 1 (`PC_ENT`) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `size_emp` × `indic_is` × `unit` × `nace_r2`.
Key declared in `clean.validate.primary_key`: `[year, geo, size_emp, indic_is, unit, nace_r2]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 6,789 (24.4%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 25,516 (91.8%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | `year` × `geo` × `indic_is` | 1,671 |
| `mart_sintesi` | `year` × `country` × `indic_is` | 386 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
