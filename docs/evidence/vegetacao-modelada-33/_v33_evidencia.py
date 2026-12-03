"""Varredura dos ponteiros da EVIDENCIA da perna 33 (pasta sem selo ainda).
A regua da casa exclui docs/evidence/ porque la o ponteiro descreve a arvore onde a
corrida rodou; mas a folha desta perna aponta para a arvore do pouso, e um numero de
linha que era de uma arvore intermediaria e #28 com o rosto de sempre. Imprime o
conteudo da linha-alvo em HEAD para conferencia com a frase do documento.

Uso: python .tools/_v33_evidencia.py
"""
import sys
import re
import os

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
ALVOS = ["src/world/vegetation.gd", "src/rendering/vegetation_fx.gd",
         "tests/vegetation_world_test.gd", "src/main.gd", "src/ui/hud.gd"]
PAD = re.compile(r"(?:\.\./)*(?:src/|tests/)?([A-Za-z_0-9-]+\.gd)#L(\d+)(?:-L(\d+))?")
BASE = re.compile(r"[0-9a-f]{7,40}:")
PASTA = "docs/evidence/vegetacao-modelada-33"

linhas = {}
for arq in ALVOS:
    cab = arq.split("/")[-1]
    linhas[cab] = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read().split("\n")

total = 0
for nome in sorted(os.listdir(os.path.join(RAIZ, PASTA))):
    if not nome.endswith(".md"):
        continue
    arq = f"{PASTA}/{nome}"
    texto = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read()
    for li, linha in enumerate(texto.split("\n")):
        for m in PAD.finditer(linha):
            cab = m.group(1)
            if cab not in linhas:
                continue
            ini = int(m.group(2))
            if BASE.search(linha[max(0, m.start() - 46):m.start()].rstrip()):
                continue
            fim = int(m.group(3)) if m.group(3) else ini
            corpo = []
            for n in range(ini, min(fim, len(linhas[cab])) + 1):
                corpo.append(f"{n}:[{linhas[cab][n - 1].strip()[:78]}]")
            total += 1
            print(f"{arq}:{li + 1}  {cab}#{ini}-{fim}  " + " / ".join(corpo))
print(f"total de ponteiros vivos={total}")
