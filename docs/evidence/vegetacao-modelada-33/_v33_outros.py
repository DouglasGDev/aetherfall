"""Régua de rotulo-vs-alvo para os tres arquivos que a perna 33 reescreveu.

Por que nao e a comparaao com a base: o dossier 33 cita codigo NOVO (linhas que nao
existiam em 9680fea), entao "a linha da base e outra ai" nao prova nada. O que a casa
cobra e o #28: o rotulo tem de nomear peca que esta na linha alvo desta arvore.

Uso: python .tools/_v33_outros.py
"""
import subprocess
import sys
import re
import os

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
ALVOS = ["src/world/vegetation.gd", "src/rendering/vegetation_fx.gd",
         "tests/vegetation_world_test.gd"]
LIN = {a: open(os.path.join(RAIZ, a), encoding="utf-8", newline="").read().split("\n")
       for a in ALVOS}

PARADAS = {"func", "const", "var", "let", "void", "int", "arr", "array", "gd", "src",
           "tests", "main", "the", "and", "com", "nao", "que", "para", "sobre", "linha",
           "linhas", "idem", "acima", "abaixo", "target", "medido", "medida", "checagem",
           "gate", "dossie", "secao", "este", "essa", "esse", "modo", "teto", "numero"}

def tokens(s):
    out = []
    for t in re.findall(r"[A-Za-z_][A-Za-z0-9_]{3,}", s):
        if t.lower() in PARADAS:
            continue
        out.append(t)
    return out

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

nomes = "|".join(re.escape(a) for a in ALVOS)
PAD = re.compile(r"(?:\.\./)*(?:" + nomes + r")#L(\d+)(?:-L(\d+))?")
REV = re.compile(r"[0-9a-f]{7,40}:$")

total = 0
ruins = 0
branco = 0
for arq in corpus:
    try:
        texto = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read()
    except OSError:
        continue
    for li, linha in enumerate(texto.split("\n"), 1):
        if "res://" in linha:
            continue
        for m in PAD.finditer(linha):
            alvo = m.group(0).split("#L")[0]
            alvo = alvo[alvo.rfind("/") + 1:]
            alvo = [a for a in ALVOS if a.endswith("/" + alvo) or a.endswith(alvo)][0]
            ini = m.start()
            if REV.search(linha[max(0, ini - 46):ini].rstrip()):
                continue
            a = int(m.group(1))
            b = int(m.group(2)) if m.group(2) else a
            total += 1
            L = LIN[alvo]
            if b > len(L) or a < 1:
                print(f"  FORA DO ARQUIVO {arq}:{li} {alvo}:{a}-{b} (tem {len(L)})")
                ruins += 1
                continue
            corpo = "\n".join(x.strip() for x in L[max(0, a - 1):min(b, len(L))])
            if not corpo.strip():
                print(f"  ALVO BRANCO {arq}:{li} {alvo}:{a}")
                branco += 1
                continue
            ri = linha.rfind("[", 0, ini)
            rf = linha.rfind("]", 0, ini)
            rot = linha[ri + 1:rf] if (ri >= 0 and rf > ri and (rf - ri) <= 200) else ""
            limpo = re.sub(r"[A-Za-z_0-9./\-]*\.gd", " ", rot)
            nomeados = [t for t in tokens(limpo) if t not in corpo]
            if nomeados:
                print(f"  {arq}:{li}  {alvo}:{a}-{b}  rotulo=[{rot[:70]}]")
                print(f"     nomes ausentes do alvo: {nomeados}")
                print(f"     alvo=[{corpo[:110].replace(chr(10), ' | ')}]")
                ruins += 1

print(f"ponteiros={total} rótulo divergente={ruins} alvo branco={branco}")
