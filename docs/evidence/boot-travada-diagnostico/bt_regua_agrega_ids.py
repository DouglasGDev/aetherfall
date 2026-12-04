"""Agrega bt_regua_ids_50f0fae.log: a ferramenta nao imprime totais.

Rodar de dentro desta pasta:  python bt_regua_agrega_ids.py
Com outro log (uma ponta nova da mesma regua):  python bt_regua_agrega_ids.py CAMINHO
"""
import re
import sys

LOG = sys.argv[1] if len(sys.argv) > 1 else "bt_regua_ids_50f0fae.log"

folhas = 0
com_ausencia = 0
citados = 0
ausencias = 0
tokens = set()

with open(LOG, encoding="utf-8") as f:
    for line in f:
        line = line.rstrip("\n")
        m = re.match(r"^== (.+?) -- identificadores citados em backticks: (\d+)$", line)
        if m:
            folhas += 1
            citados += int(m.group(2))
            continue
        if "AUSENTES" in line:
            com_ausencia += 1
            termos = [t.strip() for t in line.split(": ", 1)[1].split(",") if t.strip()]
            ausencias += len(termos)
            tokens.update(termos)

print(f"folhas={folhas} com_ausencia={com_ausencia} citados={citados} "
      f"ausencias={ausencias} distintos={len(tokens)}")
