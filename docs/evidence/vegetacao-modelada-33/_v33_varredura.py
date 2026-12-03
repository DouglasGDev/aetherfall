"""Varredura dos ponteiros que a perna 33 moveu: vegetation.gd, vegetation_fx.gd e
o runner da vegetacao. A regua numerica da casa (check_doc_anchors.py) so ve alvo
branco, fora do arquivo e rotulo fora do corpo; um ponteiro que cai em linha
valida e errada e o #28 com o rosto de sempre. Esta passada imprime, para cada
ponteiro dos tres arquivos, o conteudo da linha-alvo em HEAD, para conferencia
olho a olho com o que a frase do documento diz.

Uso: python .tools/_v33_varredura.py
"""
import subprocess
import sys
import re
import os

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
ALVOS = ["src/world/vegetation.gd", "src/rendering/vegetation_fx.gd",
         "tests/vegetation_world_test.gd"]
PAD = re.compile(r"(?:\.\./)*(?:src/|tests/)?([A-Za-z_0-9]+\.gd)#L(\d+)(?:-L(\d+))?")
BASE = re.compile(r"[0-9a-f]{7,40}:")

listos = subprocess.run(["git", "ls-files", "-z", "*.md"], cwd=RAIZ,
                        capture_output=True, text=True).stdout.split("\0")
nao_listos = subprocess.run(["git", "ls-files", "-z", "--others", "--exclude-standard", "*.md"],
                            cwd=RAIZ, capture_output=True, text=True).stdout.split("\0")
corpus = []
for f in listos + nao_listos:
    if not f or f.startswith("docs/evidence/") or f == "THIRD_PARTY_LICENSES.md":
        continue
    if f not in corpus:
        corpus.append(f)

linhas = {}
for arq in ALVOS:
    cab = arq.split("/")[-1]
    linhas[cab] = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read().split("\n")

total = 0
for arq in corpus:
    try:
        texto = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read()
    except OSError:
        continue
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
