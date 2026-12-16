# Technical notes — eurostat_area_nuts3

## Source

- Eurostat, dataflow `REG_AREA3` (area by NUTS 3 region)
- Channel: `sdmx` plugin, agency `ESTAT`
- `source_id`: `eurostat`
- Update: annual

## Structure

| | |
|---|---|
| Clean rows | 65,240 |
| Columns | 16 |
| Years | 14 |
| Geographies | 2,330 |
| Units | 1 (`KM2`) |
| Land-use classes | `TOTAL`, `L0008` |

The clean layer joins `freq`, `unit`, `landuse` and `geo` from SDMX codelists,
then maps `LEVEL` to `nuts_level` and derives `parent_code`.

## Grain and key

One row = **year × geo × unit × landuse**.
Key (verified on the data, not yet declared in `clean.validate`):
`[year, geo, unit, landuse]` — 0 duplicates, 0 nulls on the key.

## Quality (run 2026-12-15)

- `value` nulls: 11,512 (17.6%) — legitimate coverage gaps for some
  geographies/years; `value` is not `not_null`.
- `value` min 14, max 4,473,680 (km²).
- `nuts_level`: country, NUTS1, NUTS2, NUTS3; 37 countries.
- `LANDUSE` distinguishes total area from the `L0008` class: filter it before
  summing.

## Marts

| Table | Grain | Rows |
|---|---|---:|
| `mart_geo_benchmark` | year × geo × unit | 44,680 |
| `mart_sintesi` | year × country | 496 |
| `mart_trend` | geo | 1,756 |

## Quirks

- Area values are **km²**, not hectares or percentages.
- Do not sum `TOTAL` and `L0008` together.
- `mart_trend` is a growth summary (`first_year`/`last_year`/`cagr_pct`), not a
  time series: use `mart_geo_benchmark` for `year` series.
- GEO comes from the native ESTAT codelist; obsolete NUTS codes are kept in the
  data but have no `nuts_level`.

## Waivers

`value` is nullable by documented choice; the key is verified on the data
(0 duplicates, 0 nulls), but it is not yet declared in
`clean.validate.primary_key` (model-standard follow-up).
