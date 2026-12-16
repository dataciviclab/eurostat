# Technical notes — eurostat_crime_nuts3

## Source

- Eurostat, dataflow `CRIM_GEN_REG` (police-recorded offences by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`
- Update: annual

## Structure

| | |
|---|---|
| Clean rows | 436,118 |
| Columns | 16 |
| Years | 17 |
| Geographies | 1,944 |
| Countries | 37 |
| ICCS categories | 7 |
| Units | `NR`, `P_HTHAB` |

## Grain and key

One row = **year × geo × ICCS category × unit**.
Key (verified on the data, not yet declared in `clean.validate`):
`[year, geo, iccs, unit]` — 0 duplicates, 0 nulls on the key.

## Quality (run 2026-12-15)

- `value` nulls: 132,572 (30.4%) — legitimate gaps, especially for countries
  that do not report a category or a per-capita unit. `value` is not `not_null`.
- `value` min 0, max 1,464,588.
- `NR` = absolute counts; `P_HTHAB` = per 100,000 inhabitants. Never mix them.
- `nuts_level` covers country, NUTS1, NUTS2, NUTS3; the Explorer card uses
  `nuts_level = country` for Italy and `NUTS3` for the regional map.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | year × geo × ICCS × unit | 291,154 |
| `mart_sintesi` | year × country × ICCS | 3,191 |
| `mart_trend` | geo × ICCS | 12,099 |

`mart_geo_benchmark` also exposes `media_eu_value` and
`distanza_media_eu_pct`, used by the Explorer card as the secondary line and
KPI.

## Quirks

- `mart_trend.delta_pct` is **not** a safe growth measure: on regions starting
  near zero it explodes (e.g. +12,582%). Use `delta_abs` for rankings.
- `mart_trend` is a growth summary, not a time series; use
  `mart_geo_benchmark` for `year` series.
- Offences are self-reported by police forces; cross-country comparisons need
  caution.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes keep no
  `nuts_level`.

## Waivers

`value` is nullable by documented choice; the key is verified on the data
(0 duplicates, 0 nulls), but it is not yet declared in
`clean.validate.primary_key` (model-standard follow-up).
