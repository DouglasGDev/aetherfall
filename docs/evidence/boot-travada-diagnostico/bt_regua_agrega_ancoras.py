"""Agrega bt_regua_ancoras_50f0fae.log e confere o censo com o rodape do log.

A extracao ingenua (sed + awk + uniq -c) fecha 215 em vez de 218 porque as linhas
de ROTULO tem espaco no nome da classe. Esta e a forma que bate com o rodape.

Rodar de dentro desta pasta:  python bt_regua_agrega_ancoras.py
Com outro log (uma ponta nova da mesma regua):  python bt_regua_agrega_ancoras.py CAMINHO
"""
import re
import sys
from collections import Counter

LOG = sys.argv[1] if len(sys.argv) > 1 else "bt_regua_ancoras_50f0fae.log"

classes = Counter()
alvos = Counter()
links = Counter()
rodape = None

with open(LOG, encoding="utf-8") as f:
    for line in f:
        line = line.rstrip("\n")
        m = re.match(r"^casos objetivos:\s+(\d+)$", line)
        if m:
            rodape = int(m.group(1))
            continue
        if not line or line.startswith("corpus "):
            continue
        m = re.match(r"^(\S+:\d+)\s+(\S+)\s+(.+?)$", line)
        if not m:
            print(f"linha nao interpretada: {line}", file=sys.stderr)
            continue
        alvo = re.sub(r"(#L\d+(-L\d+)?)?$", "", m.group(2))
        alvo = re.sub(r":\d+(-\d+)?$", "", alvo)
        classe = re.split(r"\s+\[", m.group(3), maxsplit=1)[0].strip()
        classes[classe] += 1
        if classe == "LINK QUEBRADO":
            if ".tools/" in alvo:
                links[".tools (gitignored)"] += 1
            else:
                # A familia sai do CAMINHO do alvo, nao de uma etiqueta escrita a
                # mao: a versao anterior rotulava o ponteiro da 38 de "(nao
                # rastreado)" por pressuposicao, e o pressuposto era falso — os dois
                # arquivos estao rastreados em 50f0fae, o que falta no link e o
                # prefixo "evidence/". Quem nao casa vira o alvo literal.
                m2 = re.search(r"(?:docs/)?evidence/[^/]+/", alvo)
                links[m2.group(0) if m2 else alvo] += 1
        else:
            alvos[alvo] += 1

total = sum(classes.values())
print(f"casos_parseados={total} rodape_log={rodape} batem={total == rodape}")
for classe in ("BRANCO", "ROTULO FORA DO CORPO", "LINK QUEBRADO", "FORA DO ARQUIVO"):
    print(f"  classe {classe} = {classes.get(classe, 0)}")
print("por alvo:")
for alvo, n in alvos.most_common():
    print(f"  {alvo} = {n}")
print("link quebrado por familia:")
for familia, n in links.most_common():
    print(f"  {familia} = {n}")
