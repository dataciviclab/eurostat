# Technical notes — eurostat_hospital_beds_nuts2

## Source

- Eurostat, dataflow `HLTH_RS_BDSRG2` (hospital beds by NUTS 2 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`
- Update: annual

## Structure

| | |
|---|---|
| Clean rows | 26,829 |
| Columns | 14 |
| Years | 33 |
| Geographies | 273 |
| Countries | 28 |
| Units | `NR`, `HAB_P`, `P_HTHAB` |

## Grain and key

One row = **year × geo × unit**.
Key (verified on the data, not yet declared in `clean.validate`):
`[year, geo, unit]` — 0 duplicates, 0 nulls on the key.

## Quality (run 2026-12-15)

- `value` nulls: 12,892 (48.1%) — legitimate gaps: not every country reports all
  three units for every year. `value` is not `not_null`.
- `value` min 7, max 790,851.
- `NR` = absolute beds; `HAB_P` = beds per inhabitant; `P_HTHAB` = beds per
  100,000 inhabitants. Never sum across units.
- `nuts_level` only country and NUTS2 in this flow (no NUTS3).

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | year × geo × unit | 13,937 |
| `mart_sintesi` | year × country | 809 |
| `mart_trend` | geo | 270 |

## Quirks

- Coverage is sparse: 48% null on `value` is expected, not an ingestion bug.
- Use `P_HTHAB` for cross-country comparisons; `NR` is size-dependent.
- `mart_trend` is a growth summary (`first_year`/`last_year`/`cagr_pct`), not a
  time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes keep no
  `nuts_level`.

## Waivers

`value` is nullable by documented choice; the key is verified on the data
(0 duplicates, 0 nulls), but it is not yet declared in
`clean.validate.primary_key` (model-standard follow-up).
