# Technical notes — eurostat_nama10_gdp

## Source

- Eurostat, dataflow `NAMA_10_GDP` (Economy / GDP expenditure)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 1,808,358 |
| Columns | 16 |
| Years | 1975–2025 (51) |
| Geographies | 46 |
| Countries | 40 |
| Frequency | `A` |
| Units | 32 (`CLV05_MEUR`, `CLV05_MNAC`, `CLV10_MEUR`, `CLV10_MNAC`, `CLV15_MEUR`, `CLV15_MNAC`, `CLV20_MEUR`, `CLV20_MNAC`…) |

The clean layer enriches the raw data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = `year` × `geo` × `unit` × `na_item`.
Key declared in `clean.validate.primary_key`: `[year, geo, unit, na_item]` — verified on the local 2026 clean: 0 duplicates, 0 nulls on the key.

`freq` is constant (`A`) and is not part of the key.

## Quality

- Nulls on the key: 0.
- `value` nulls: 720,258 (39.8%) — legitimate Eurostat coverage gaps; `value` is not `not_null`.
- `flag` nulls: 1,771,476 (98.0%) — expected: the flag is present only when needed.
- `nuts_level`/`country` are derived from the native ESTAT GEO codelist; aggregate or obsolete codes may have no NUTS level.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_expenditure` | `year` × `country` × `unit` | 6,018 |

## Quirks

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator.
- Different `unit` values are different measures (counts, rates, per-capita, indices, …): never mix them in the same sum or chart.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
