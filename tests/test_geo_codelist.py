"""Contract test for the native ESTAT GEO codelist mapping.

The NUTS hierarchy is derived from the ESTAT GEO codelist annotations
(`LEVEL`, `IS_STANDARD_CODE`) inside each dataset's clean.sql. This test
protects the mapping from annotation drift and keeps the CTE aligned
across all migrated datasets.
"""

from __future__ import annotations

import re
from pathlib import Path

import duckdb
import pytest
import yaml

pytestmark = pytest.mark.contract

ROOT = Path(__file__).resolve().parent.parent
DATASETS = ROOT / "datasets"

GEO_CTE_RE = re.compile(
    r"WITH\s+geo\s+AS\s*\((.*?)\n\)\s*\nSELECT", re.DOTALL | re.IGNORECASE
)


def _clean_sql_with_cte() -> dict[Path, str]:
    found: dict[Path, str] = {}
    for path in sorted(DATASETS.glob("*/sql/clean.sql")):
        match = GEO_CTE_RE.search(path.read_text(encoding="utf-8"))
        if match:
            found[path] = match.group(1)
    return found


def _normalized(sql: str) -> str:
    return re.sub(r"\s+", " ", sql).strip()


def _has_geo_support(dataset_yml: Path) -> bool:
    config = yaml.safe_load(dataset_yml.read_text(encoding="utf-8"))
    return any(
        isinstance(s, dict) and s.get("name") == "geo" and s.get("type") == "codelist"
        for s in (config.get("support") or [])
    )


def test_geo_cte_is_shared_by_all_migrated_datasets() -> None:
    ctes = _clean_sql_with_cte()
    assert ctes, "nessun clean.sql con CTE geo"

    migrated = {
        path.parent for path in DATASETS.glob("*/dataset.yml") if _has_geo_support(path)
    }
    with_cte = {path.parent.parent for path in ctes}
    assert migrated == with_cte, "dataset con support geo e CTE geo disallineati"

    signatures = {_normalized(sql) for sql in ctes.values()}
    assert len(signatures) == 1, "la CTE geo non e' identica in tutti i dataset"


def test_geo_mapping_from_estat_annotations(tmp_path: Path) -> None:
    ctes = _clean_sql_with_cte()
    assert ctes
    cte = next(iter(ctes.values())).replace(
        "{support.geo.path}", str(tmp_path / "geo.parquet")
    )

    fixture = tmp_path / "geo.parquet"
    con = duckdb.connect()
    con.execute(
        "CREATE TABLE fixture ("
        "code VARCHAR, label_en VARCHAR, IS_STANDARD_CODE VARCHAR, LEVEL VARCHAR)"
    )
    con.executemany(
        "INSERT INTO fixture VALUES (?, ?, ?, ?)",
        [
            ("IT", "Italy", "Y", "0"),
            ("ITC", "Nord-Ovest", "Y", "1"),
            ("ITC1", "Piemonte", "Y", "2"),
            ("ITC11", "Torino", "Y", "3"),
            ("EU27_2020", "European Union - 27 countries (from 2020)", "Y", "AGG"),
            ("ITG1", "Sicilia (obsoleto)", "O", "2"),
            ("AME_X_N", "Latin America and the Caribbean", "M", "OTH"),
        ],
    )
    con.execute(f"COPY fixture TO '{fixture}' (FORMAT PARQUET)")

    rows = con.execute(
        f"WITH geo AS ({cte}) "
        "SELECT code, nuts_level, parent_code FROM geo ORDER BY code"
    ).fetchall()
    assert rows == [
        ("AME_X_N", None, None),
        ("EU27_2020", None, None),
        ("IT", "country", None),
        ("ITC", "NUTS1", "IT"),
        ("ITC1", "NUTS2", "ITC"),
        ("ITC11", "NUTS3", "ITC1"),
        ("ITG1", None, None),
    ]
