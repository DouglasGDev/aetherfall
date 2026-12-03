"""Confere, por conteudo, o resultado do `_v33_status_reanchor.py` (face do #28).

Por que esta folha precisa de um terceiro instrumento: a varredura de identidade e de
**disparo unico** contra a base fixa `2594fd4`. Depois do conserto ela ainda imprime os
mesmos ponteiros como "MOVEU (+4)" — porque agora o numero da folha ja esta em coordenada
de ponta, quatro linhas a frente da base. Esse residuo e esperado e nao prova nada. O que
prova e a afirmacao invertida: para cada ponteiro re-ancorado, a linha que ele cita AGORA
tem de ser o conteudo que a base tinha QUATRO linhas atras.

Uso: python docs/evidence/vegetacao-modelada-33/_v33_status_confere.py [--detalhe]
"""
import os
import re
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
BASE = "2594fd4"
ALVO = "docs/melhorias-status.md"
DESLOC = 4          # as duas insercoes desta perna no status: 1824 e 1896
DETALHE = "--detalhe" in sys.argv

PAD = re.compile(r"(?:\.\./)*(?:docs/)?melhorias-status\.md(?::|#L)(\d+)")
REV = re.compile(r"[0-9a-f]{7,40}:$")

base = subprocess.run(["git", "show", f"{BASE}:{ALVO}"], cwd=RAIZ,
                      capture_output=True, text=True, encoding="utf-8",
                      errors="replace").stdout.replace("\r\n", "\n").split("\n")
head = open(os.path.join(RAIZ, ALVO), encoding="utf-8", newline="").read().replace("\r\n", "\n").split("\n")

loc = subprocess.run(["git", "ls-files", "-z", "*.md"], cwd=RAIZ,
                     capture_output=True, text=True).stdout.split("\0")
loc += subprocess.run(["git", "ls-files", "-z", "--others", "--exclude-standard", "*.md"],
                      cwd=RAIZ, capture_output=True, text=True).stdout.split("\0")
corpus = []
for f in loc:
    # `or f == ALVO`: o status se autocita e o `git ls-files` dele devolve a mesma folha que o
    # `corpus.append(ALVO)` abaixo acrescenta. Sem esta cláusula as 8 autocitações entravam
    # duas vezes no censo impresso — é o #274, e o `cache` do reanchor é o que impedia o
    # mesmo defeito de virar duas escritas no disco.
    if (not f or f.startswith("docs/evidence/") or f == "THIRD_PARTY_LICENSES.md"
            or f == ALVO):
        continue
    if f not in corpus:
        corpus.append(f)
corpus.append(ALVO)

ok = 0
same = 0
ruim = 0
for arq in corpus:
    try:
        texto = open(os.path.join(RAIZ, arq), encoding="utf-8", newline="").read()
    except OSError:
        continue
    cerca = False
    for li, linha in enumerate(texto.split("\n"), 1):
        if linha.strip().startswith("```"):
            cerca = not cerca
            continue
        if cerca or "res://" in linha:
            continue
        for m in PAD.finditer(linha):
            if REV.search(linha[max(0, m.start() - 46):m.start()].rstrip()):
                continue
            n = int(m.group(1))
            if n < 1 or n > len(head):
                print(f"  FORA {arq}:{li} -> {ALVO}:{n}")
                ruim += 1
                continue
            atual = head[n - 1].strip()
            if not atual:
                print(f"  BRANCO {arq}:{li} -> {ALVO}:{n}")
                ruim += 1
            elif n - DESLOC >= 1 and base[n - DESLOC - 1].strip() == atual:
                ok += 1                     # o +4 desta perna confere linha a linha
                if DETALHE:
                    print(f"  +4 {arq}:{li} -> {ALVO}:{n}")
            elif base[n - 1].strip() == atual:
                same += 1                   # faixa anterior as duas insercoes: nao havia o que mover
                if DETALHE:
                    print(f"  igual {arq}:{li} -> {ALVO}:{n}")
            else:
                # Casos legitimos desta classe: o ponteiro caiu numa faixa do status que a
                # propria perna REESCREVEU (nao deslocou) — aqui e o paragrafo da linha 230 do
                # proprio status, cujas labels de `main.gd` ganharam +6 e o conteudo da base
                # nao existe mais inteiro em lugar nenhum.
                # A folha continua certa: o alvo e o MESMO paragrafo, nao-branco.
                print(f"  SEM +4 {arq}:{li} -> {ALVO}:{n}  (base:{n} e base:{n - DESLOC} divergem do disco)")
                print(f"       disco: {atual[:78]}")
                print(f"       base : {base[n - 1].strip()[:78]}")
                ruim += 1

print(f"ponteiros conferidos por conteudo: deslocados={ok} intactos={same} fora/branco/sem+4={ruim}")
