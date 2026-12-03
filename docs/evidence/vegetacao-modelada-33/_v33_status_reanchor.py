"""Re-ancora os ponteiros do `docs/melhorias-status.md` que a perna 33 deslocou.

Companheiro de escrita do `_v33_status_drift.py`: a varredura mede para onde o conteudo
foi, esta folha move o numero. Cada delta e decidido por identidade de conteudo (a linha
da base reaparece em um unico ponto do HEAD), nunca por aritmetica de diff — e a faixa
acompanha o primeiro numero, porque as duas pontas caem na mesma regiao do arquivo.

Transcricao nao e ponteiro vivo: o interior de bloco cercado (` ``` `), o prefixo de
revisao e a prosa com `res://` ficam de fora, pela mesma razao que a regua de ancoras
exclui o prefixo de revisao por design.

Disparo unico contra a base fixa, e isso e o que a folha precisa dizer em vez de "idempotente":
depois de aplicado, o numero ja movido nao bate mais com o conteudo da linha dita na base,
entao re-rodar contra a mesma `BASE` acusaria outro `+4` e a segunda passada falsificaria a
folha. Quem crescer o status de novo re-deriva a `BASE` (o commit que publicou a ultima
regua), nao o numero.

Uso: python docs/evidence/vegetacao-modelada-33/_v33_status_reanchor.py [--aplica]
"""
import os
import re
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
BASE = "2594fd4"
ALVO = "docs/melhorias-status.md"
APLICA = "--aplica" in sys.argv

PAD = re.compile(r"((?:\.\./)*(?:docs/)?melhorias-status\.md(?::|#L)(\d+))(-L?\d+)?")
REV = re.compile(r"[0-9a-f]{7,40}:$")

base = subprocess.run(["git", "show", f"{BASE}:{ALVO}"], cwd=RAIZ,
                      capture_output=True, text=True, encoding="utf-8",
                      errors="replace").stdout.replace("\r\n", "\n").split("\n")
head = open(os.path.join(RAIZ, ALVO), encoding="utf-8", newline="").read().replace("\r\n", "\n").split("\n")
cache = {ALVO: head}


def linhas(arq):
    if arq not in cache:
        cache[arq] = open(os.path.join(RAIZ, arq), encoding="utf-8",
                          newline="").read().replace("\r\n", "\n").split("\n")
    return cache[arq]


def delta(n):
    """Para onde o conteudo da base na linha n foi no HEAD (0 = nada a mover)."""
    if n < 1 or n > len(base) or n > len(head):
        return 0
    antigo = base[n - 1].strip()
    if not antigo or antigo == head[n - 1].strip():
        return 0
    hits = [i + 1 for i, l in enumerate(head) if l.strip() == antigo]
    return hits[0] - n if len(hits) == 1 else 0


loc = subprocess.run(["git", "ls-files", "-z", "*.md"], cwd=RAIZ,
                     capture_output=True, text=True).stdout.split("\0")
loc += subprocess.run(["git", "ls-files", "-z", "--others", "--exclude-standard", "*.md"],
                      cwd=RAIZ, capture_output=True, text=True).stdout.split("\0")
corpus = []
for f in loc:
    # `or f == ALVO`: ver `_v33_status_confere.py`. O `cache = {ALVO: head}` da linha 39 é o
    # que fazia a segunda entrada da folha-alvo reescrever o mesmo texto, então o disco
    # nunca saiu com +8 — só o censo impresso saía com as 8 autocitações contadas duas
    # vezes (#274).
    if (not f or f.startswith("docs/evidence/") or f == "THIRD_PARTY_LICENSES.md"
            or f == ALVO):
        continue
    if f not in corpus:
        corpus.append(f)
corpus.append(ALVO)

movidos = 0
folhas = 0
for arq in corpus:
    L = linhas(arq)
    nova = list(L)
    cerca = False
    mudou = False
    for li, linha in enumerate(L):
        if linha.strip().startswith("```"):
            cerca = not cerca
            continue
        if cerca or "res://" in linha:
            continue
        saida = ""
        pos = 0
        for m in PAD.finditer(linha):
            ini = m.start()
            if REV.search(linha[max(0, ini - 46):ini].rstrip()):
                continue
            n = int(m.group(2))
            d = delta(n)
            if d == 0:
                continue
            movidos += 1
            dito = m.group(1)
            cauda = m.group(3) or ""
            # o numero reconstruido por fatia, nao por replace: "12113" pode aparecer
            # mais de uma vez no token quando a folha e o numero share prefixo
            novo = dito[:m.start(2) - m.start(1)] + str(n + d)
            if cauda:
                fim = int(re.sub(r"^-L?", "", cauda))
                novo += ("-L" if cauda.startswith("-L") else "-") + str(fim + d)
            saida += linha[pos:m.start(1)] + novo
            pos = m.end(1) + len(cauda)
            print(f"  {arq}:{li + 1}  {dito}{cauda} -> {novo}")
            mudou = True
        if mudou:
            nova[li] = saida + linha[pos:]
    if mudou and APLICA:
        with open(os.path.join(RAIZ, arq), "w", encoding="utf-8", newline="") as f:
            f.write("\n".join(nova))
        folhas += 1

print(f"numeros movidos={movidos}  folhas reescritas={folhas if APLICA else 0}"
      f"  ({'APLICADO' if APLICA else 'simulacao'})")
