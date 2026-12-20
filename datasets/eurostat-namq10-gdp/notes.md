# Technical notes — eurostat_namq10_gdp

## Source

- Eurostat, dataflow `NAMQ_10_GDP` (Economy / GDP quarterly)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`

## Structure

| | |
|---|---|
| Clean rows | 13,155,675 (registry, 2026) |
| Columns | 18 |
| Years | 1995–2026 |
| Frequency | `Q` |

The clean layer enriches the raw quarterly data with codelist labels and the geographic hierarchy (`nuts_level`, `parent_code`, `country`). `year` and `quarter` are extracted from the raw `YYYY-Qn` period.

## Grain and key

One row = `year` × `quarter` × `geo` × `unit` × `s_adj` × `na_item`.
Key declared in `clean.validate.primary_key`: `[year, quarter, geo, unit, s_adj, na_item]`. Local `out/` clean is not present in this workspace, so uniqueness was not re-checked locally.

`freq` is constant (`Q`) and is not part of the key.

## Quality

- `value` is nullable by design: Eurostat publishes gaps when a country/region does not report an indicator; `value` is not `not_null`.
- `flag` is present only when needed (coverage/status notes).

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_quarterly` | `year` × `quarter` × `country` × `geo` × `na_item` | n/a |

## Quirks

- Quarterly GDP; `mart_quarterly` filters to headline indicators (`s_adj = 'SCA'`, selected `na_item`, `unit = 'CLV_PCH_PRE'`).
- `value` is nullable by design; `flag` is present only when needed.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the data but have no `nuts_level`.
