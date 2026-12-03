"""Varredura de deriva nos ponteiros do `docs/melhorias-status.md` (face do #28).

Por que esta folha precisa dela: a perna 33 escreve seccoes novas no status, e toda
linha inserida desloca os numeros que as outras folhas citam. A regua da casa so ve o
ponteiro quando a linha-alvo fica branca ou quando o rotulo nao nomeia peca nenhuma da
faixa - um ponteiro valido, em faixa, apontando para outra frase passa verde. Entao a
perna compara o conteudo: le a linha-alvo na base (`2594fd4`, a arvore onde o registro
da pauta publicou as tres reguas), procura o MESMO conteudo no HEAD e imprime para onde
ele foi.

Um ponteiro so entra como "moveu" quando o conteudo da base e unico no HEAD - sem
unicidade a folha nao pode afirmar para qual linha re-derivar.

Transcricao nao e ponteiro vivo: o que esta dentro de bloco cercado (```) e a saida de
uma regua archivada, linha por linha. Shiftar esse numero falsifica a testemunha
(mandato 1), entao a varredura ignora o interior de cerca - e o mesmo ja vale para o
prefixo de revisao, que a regua de ancoras exclui por design.

Uso: python docs/evidence/vegetacao-modelada-33/_v33_status_drift.py
"""
import os
import re
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8")

RAIZ = "C:/Aetherfall"
BASE = "2594fd4"
ALVO = "docs/melhorias-status.md"

# `arquivo:NNNN` nu e `arquivo#LNNNN` / `#LNNNN-LNNNN` (link) - as duas formas que a
# casa usa para citar o status, com o prefixo de pasta ou o link relativo opcional.
PAD = re.compile(r"(?:\.\./)*(?:docs/)?melhorias-status\.md(?::|#L)(\d+)")
REV = re.compile(r"[0-9a-f]{7,40}:$")

base = subprocess.run(["git", "show", f"{BASE}:{ALVO}"], cwd=RAIZ,
                      capture_output=True, text=True, encoding="utf-8",
                      errors="replace").stdout.replace("\r\n", "\n").split("\n")
head = open(os.path.join(RAIZ, ALVO), encoding="utf-8", newline="").read().replace("\r\n", "\n").split("\n")
print(f"status: base {BASE} tem {len(base)} linhas, HEAD tem {len(head)} (delta {len(head) - len(base):+d})")

loc = subprocess.run(["git", "ls-files", "-z", "*.md"], cwd=RAIZ,
                     capture_output=True, text=True).stdout.split("\0")
loc += subprocess.run(["git", "ls-files", "-z", "--others", "--exclude-standard", "*.md"],
                      cwd=RAIZ, capture_output=True, text=True).stdout.split("\0")
corpus = []
for f in loc:
    if not f or f.startswith("docs/evidence/") or f == "THIRD_PARTY_LICENSES.md" or f == ALVO:
        continue
    if f not in corpus:
        corpus.append(f)
# o status se autocita, e a face do #28 que a casa cobra vale la tambem
corpus.append(ALVO)

fora = 0
branco = 0
moveu = 0
iguais = 0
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
        if cerca:
            continue        # saida de regua archivada nao e afirmacao sobre agora
        if "res://" in linha:
            continue
        for m in PAD.finditer(linha):
            ini = m.start()
            if REV.search(linha[max(0, ini - 46):ini].rstrip()):
                continue          # cita qualificado por revisao nao e deriva viva
            n = int(m.group(1))
            if n > len(base) or n > len(head) or n < 1:
                print(f"  FORA {arq}:{li} -> {ALVO}:{n} (base {len(base)}, HEAD {len(head)})")
                fora += 1
                continue
            antigo = base[n - 1].strip()
            novo = head[n - 1].strip()
            if not novo:
                print(f"  BRANCO {arq}:{li} -> {ALVO}:{n}  (base dizia: {antigo[:88]})")
                branco += 1
            if antigo == novo:
                iguais += 1
                continue
            if not antigo:
                iguais += 1        # linha em branco na base: nada a reencontrar
                continue
            hits = [i + 1 for i, l in enumerate(head) if l.strip() == antigo]
            if len(hits) == 1:
                print(f"  MOVEU {arq}:{li} -> {ALVO}:{n} esta em {hits[0]} ({hits[0] - n:+d})")
                moveu += 1
            else:
                print(f"  SEM UNICIDADE {arq}:{li} -> {ALVO}:{n} ({len(hits)} ocorrencias do conteudo)")

print(f"ponteiros para o status: iguais={iguais} moveu={moveu} branco={branco} fora={fora}")
