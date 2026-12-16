# Technical notes — eurostat_gdp_nuts3

## Source

- Eurostat, dataflow `NAMA_10R_3GDP` (GDP at current market prices by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`
- Update: annual; no `freshness` (the SDMX plugin does not expose HTTP
  validators in the `probe` form)

## Structure

| | |
|---|---|
| Clean rows | 308,950 |
| Columns | 14 |
| Geographies | 1,814 |
| Years | 25 (2000–2024) |
| Units | 7 |
| Frequency | 1 (`A`) |

The clean layer enriches the raw data with codelist labels and the geographic
hierarchy (`nuts_level`, `parent_code`, `country`).

## Grain and key

One row = **geography × year × unit**.
Key (verified on the data, not yet declared in `clean.validate`):
`[geo, year, unit]` — 308,950 distinct keys, 0 duplicates.

`freq` is constant (`A`) and is not part of the key.

## Quality (run 2026-12-15)

- Nulls on the key: 0.
- `value` nulls: 12,628 (4.1%) — **legitimate Eurostat coverage gaps**
  (mostly per-capita units and recent years). Therefore `value` is **not** in
  `not_null`.
- `flag` nulls: 285,879 (92.5%) — expected, the flag is present only when needed.
- `nuts_level`/`country` nulls: 175 (EU/EA/… aggregates).
- `nuts_parent_code` nulls: 6,025.
- `value` min 0, max 81,447,664.

## Codelists and GEO hierarchy

- `freq`, `unit`, `flag`, `geo`: `support: type: codelist` (SDMX ESTAT),
  resolved via `{support.*.path}`. No hardcoded relative paths.
- `geo` uses the ESTAT codelist **`LEVEL`** annotation:
  `0`=country, `1/2/3`=NUTS1/2/3, `AGG`=aggregate (no NUTS level).
- `parent_code` is derived from the NUTS code by dropping the last character;
  no repo CSV and no refresh script: the codelist has `max_age_days: 30` and
  the toolkit refetches it automatically.
- Equivalence check (2026-12-15): clean before/after → **308,950 rows,
  0 differences** across all columns, same NUTS distributions and nulls.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | year × geo × unit | 296,147 |
| `mart_sintesi` | year × country | 814 |
| `mart_trend` | geo | 1,728 |

`mart_geo_benchmark` excludes rows with null `value` and geographies without
`nuts_level`: 308,950 − 12,628 − 175 = 296,147.

## Quirks

- `unit` mixes absolute values (`MIO_EUR`, `MIO_NAC`, `MIO_PPS_EU27_2020`) and
  per-capita values (`EUR_HAB`, `PPS_HAB`, …): never sum across units.
- The `registry:` block (dataflow/theme/nuts_level) is read by the registry
  builder but is not documented in `config-schema.md`.
- `time_coverage` 2000–2024 describes the content; `years: [2026]` is the
  run/partition year.

## Waivers

`value` is not `not_null` by documented choice; the key is verified on the
data (0 duplicates, 0 nulls), but it is not yet declared in
`clean.validate.primary_key` (model-standard follow-up).
