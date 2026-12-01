"""Semantica del compose di confronto Eurostat.

Il toolkit valida già la parte formale (schema, chiave, not-null, min_rows).
Questa suite protegge ciò che il toolkit non può controllare:

  • `media_ue` è costante per (anno, indicatore, unità, livello) — è calcolata
    sul livello, non sull'Europa intera: usarla tra livelli diversi è un errore;
  • il benchmark esiste solo sull'unità di normalizzazione del dataset;
  • `aggregato` coincide con "nessun paese" (le geografie non reali).

Salta se il mart non è stato costruito (checkout pulito / CI).
"""

from __future__ import annotations

import pathlib

import duckdb
import pytest
import yaml

pytestmark = pytest.mark.contract

ROOT = pathlib.Path(__file__).resolve().parent.parent
MART = ROOT / "out" / "data" / "mart" / "eurostat_confronto"
COMPOSE_YML = ROOT / "compose" / "eurostat-confronto" / "dataset.yml"

INDICATORI = {
    "pil_regionale",
    "occupazione_culturale",
    "poverta_energetica",
    "posti_letto_ospedalieri",
    "disuguaglianza_reddito",
    "posti_letto_lungodegenza",
    "medici",
    "densita_popolazione",
    "rischio_poverta",
    "incidenti_stradali",
}
LIVELLI = {"country", "NUTS1", "NUTS2", "NUTS3"}

# Stessa lista usata da `mart_geo_benchmark` per calcolare la media UE.
EU27 = [
    "AT",
    "BE",
    "BG",
    "HR",
    "CY",
    "CZ",
    "DK",
    "EE",
    "FI",
    "FR",
    "DE",
    "EL",
    "HU",
    "IE",
    "IT",
    "LV",
    "LT",
    "LU",
    "MT",
    "NL",
    "PL",
    "PT",
    "RO",
    "SK",
    "SI",
    "ES",
    "SE",
]


def _mart() -> str:
    files = sorted(MART.glob("*/mart_confronto_geo.parquet"))
    if not files:
        pytest.skip("mart_confronto_geo non costruito: esegui il compose")
    return str(files[-1])


def _query(sql: str):
    con = duckdb.connect()
    try:
        return con.execute(sql.format(mart=_mart())).fetchall()
    finally:
        con.close()


class TestSemanticaBenchmark:
    def test_media_ue_costante_per_livello(self):
        """Una sola media UE per anno/indicatore/unità/livello."""
        bad = _query(
            """
            SELECT anno, indicatore, unita, livello, count(DISTINCT media_ue) n
            FROM read_parquet('{mart}')
            WHERE media_ue IS NOT NULL
            GROUP BY 1,2,3,4 HAVING count(DISTINCT media_ue) > 1
            """
        )
        assert not bad, f"media_ue non costante: {bad[:5]}"

    def test_media_ue_dipende_dal_livello(self):
        """La media UE del PIL per abitante cambia con il livello NUTS.

        È il fatto che rende sbagliato confrontare `distanza_media_ue_pct` tra
        livelli diversi. Se la fonte unificasse la media, questo test cade e il
        contratto va aggiornato — non ignorato.
        """
        (n,) = _query(
            """
            SELECT count(DISTINCT media_ue)
            FROM read_parquet('{mart}')
            WHERE indicatore = 'pil_regionale' AND unita = 'EUR_HAB' AND anno = 2022
            """
        )[0]
        assert n >= 2, f"media UE unica tra livelli (n={n}): contratto da rivedere"

    def test_media_ue_e_la_media_non_ponderata_ue27(self):
        """La regola 2 del contratto: media semplice delle righe UE27, per livello.

        Non basta che `media_ue` sia costante: se un dataset calcolasse una
        media ponderata, il test sulla costanza resterebbe verde.
        """
        lista = ", ".join(f"'{c}'" for c in EU27)
        rows = _query(
            f"""
            SELECT livello,
                   any_value(media_ue) AS colonna,
                   avg(valore) FILTER (WHERE ref_area_paese IN ({lista})) AS ricalcolata
            FROM read_parquet('{{mart}}')
            WHERE indicatore = 'pil_regionale' AND unita = 'EUR_HAB' AND anno = 2022
            GROUP BY livello
            """
        )
        assert rows, "nessun dato PIL 2022 per il confronto"
        for livello, colonna, ricalcolata in rows:
            assert abs(colonna - ricalcolata) <= 0.2, (
                f"{livello}: media_ue {colonna} != media UE27 non ponderata {ricalcolata}"
            )

    def test_benchmark_solo_unita_di_normalizzazione(self):
        """Per dataset/anno c'è al massimo un'unità con il benchmark valorizzato."""
        bad = _query(
            """
            SELECT indicatore, anno, count(DISTINCT unita) n
            FROM read_parquet('{mart}')
            WHERE media_ue IS NOT NULL
            GROUP BY 1,2 HAVING count(DISTINCT unita) > 1
            """
        )
        assert not bad, f"benchmark su più unità: {bad[:5]}"

    def test_aggregato_coincide_con_assenza_paese(self):
        bad = _query(
            """
            SELECT count(*) FROM read_parquet('{mart}')
            WHERE aggregato != (ref_area_paese IS NULL)
            """
        )[0][0]
        assert bad == 0, f"{bad} righe con aggregato incoerente"


class TestConfig:
    def test_support_seguono_gli_anni_del_dataset(self):
        """Al bump dell'anno, i 10 support non devono restare all'anno vecchio."""
        cfg = yaml.safe_load(COMPOSE_YML.read_text())
        anni = cfg["dataset"]["years"]
        supports = cfg["support"]
        assert len(supports) == 10
        for s in supports:
            assert s["type"] == "external", s["name"]
            assert s["repo"] == "eurostat", s["name"]
            assert s["layer"] == "mart", s["name"]
            assert s["table"] == "mart_geo_benchmark", s["name"]
            assert s["years"] == anni, f"{s['name']}: anni {s['years']} != {anni}"


class TestContenuto:
    def test_indicatori_attesi(self):
        found = {
            r[0]
            for r in _query("SELECT DISTINCT indicatore FROM read_parquet('{mart}')")
        }
        assert found == INDICATORI

    def test_livelli_attesi(self):
        found = {
            r[0] for r in _query("SELECT DISTINCT livello FROM read_parquet('{mart}')")
        }
        assert found <= LIVELLI, f"livelli inattesi: {found - LIVELLI}"

    def test_valori_non_nulli_e_anni_validi(self):
        nulli, anni = _query(
            """
            SELECT count(*) FILTER (WHERE valore IS NULL),
                   count(*) FILTER (WHERE anno < 1900 OR anno > 2100)
            FROM read_parquet('{mart}')
            """
        )[0]
        assert nulli == 0
        assert anni == 0
