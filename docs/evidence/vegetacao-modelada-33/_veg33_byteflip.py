#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Monta o espelho com um byte trocado que a mutacao `byteflip` do gate da 33 le.

O braço existe para a checagem 18 (`proveniencia bate por arquivo`) provar que ela morde por SHA e nao por
ausencia: o §10 da pauta 33 promete "um byte trocado em um arquivo -> `iguais=10`". O arquivo rastreado em
`assets/vegetation/` **nao** e tocado — a copia vai para `.tools/veg33mut/`, que e gitignored, e so la o byte
100 de `grass_leafs.glb` e invertido. O tamanho nao muda, entao `bytes_iguais=11/11` continua verde e o unico
vermelho e a coluna de SHA.

Re-correr:
    python docs/evidence/vegetacao-modelada-33/_veg33_byteflip.py
    .tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg33_mut_byteflip.gd
"""
import hashlib
import os
import shutil
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
ORIGEM = os.path.join(RAIZ, "assets", "vegetation")
ESPELHO = os.path.join(RAIZ, ".tools", "veg33mut")
ALVO = "grass_leafs.glb"
POS = 100


def sha(caminho: str) -> str:
    with open(caminho, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main() -> int:
    if not os.path.isdir(ORIGEM):
        print("ERRO: %s nao existe" % ORIGEM)
        return 2
    if os.path.isdir(ESPELHO):
        shutil.rmtree(ESPELHO)
    os.makedirs(ESPELHO)
    copiados = 0
    for nome in sorted(os.listdir(ORIGEM)):
        shutil.copyfile(os.path.join(ORIGEM, nome), os.path.join(ESPELHO, nome))
        copiados += 1
    antes = sha(os.path.join(ORIGEM, ALVO))
    caminho = os.path.join(ESPELHO, ALVO)
    with open(caminho, "rb") as f:
        corpo = bytearray(f.read())
    corpo[POS] ^= 0xFF
    with open(caminho, "wb") as f:
        f.write(bytes(corpo))
    depois = sha(caminho)
    print("BYTEFLIP copiados=%d alvo=%s pos=%d tamanho=%d/%d" % (
        copiados, ALVO, POS, os.path.getsize(os.path.join(ORIGEM, ALVO)), os.path.getsize(caminho)))
    print("BYTEFLIP sha_original=%s sha_espejo=%s diferentes=%s" % (
        antes[:16], depois[:16], str(antes != depois)))
    glb = copiados // 2
    print("BYTEFLIP esperado_no_gate: sha_iguais=%d/%d bytes_iguais=%d/%d import=%d/%d" % (
        glb - 1, glb, glb, glb, glb, glb))
    return 0


if __name__ == "__main__":
    sys.exit(main())
