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

ROOT = pathlib.Path(__file__).resolve().parent.parent
MART = ROOT / "out" / "data" / "mart" / "eurostat_confronto"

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
