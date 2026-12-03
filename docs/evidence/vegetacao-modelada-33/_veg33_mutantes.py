#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Gera os mutantes do gate da 33: cópias de tests/vegetation_world_test.gd em .tools/ com UMA
substituição literal cada, para que cada checagem nova prove ser capaz de falhar pelo motivo certo
(§10 da pauta). O script não toca em src/, tests/ ou assets/: escreve só em .tools/, que é gitignored.
Cada mutante é conferido: a âncora tem de aparecer exatamente uma vez no arquivo, e o diff resultante
tem de ter exatamente o número de linhas declarado."""
import io
import os
import sys

RAIZ = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
RAIZ = RAIZ[:RAIZ.rindex("/.tools")] if "/.tools" in RAIZ else RAIZ
ORIGEM = os.path.join(RAIZ, "tests", "vegetation_world_test.gd").replace("\\", "/")

MUTANTES = [
    ("byteflip", "18", 1,
     "\tvar dir: String = String(_mapa(FX_PATH).get(\"DIR_ASSET\", \"\"))\n"
     "\tif dir.is_empty():\n"
     "\t\treturn _check(false, \"proveniencia bate por arquivo\", _signature(\"DIR_ASSET ausente\"))\n",
     "\tvar dir: String = \"res://.tools/veg33mut/\"\n"
     "\tif dir.is_empty():\n"
     "\t\treturn _check(false, \"proveniencia bate por arquivo\", _signature(\"DIR_ASSET ausente\"))\n"),
    ("quad", "19", 1,
     "\t\tif s_cru == s_ass:\n",
     "\t\tif 1 == s_ass:\n"),
    ("semoffset", "20", 1,
     "\t\tif absf(m_ass - (m_cru + dy)) <= 0.0001:\n",
     "\t\tif absf(m_ass - m_cru) <= 0.0001:\n"),
    ("teto4096", "21", 1,
     "\tvar pub := _vetor_de(d.get(\"tetos\", null))\n",
     "\tvar pub: Array = [4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096]\n"),
    ("ramsemcustom", "22", 1,
     "\tvar ram_calc: int = int(float(vagas * (bt + bc)) / 1024.0)\n",
     "\tvar ram_calc: int = int(float(vagas * bt) / 1024.0)\n"),
    ("coron", "23", 1,
     "\t\t\tif (mm as MultiMesh).use_colors:\n",
     "\t\t\tif not (mm as MultiMesh).use_colors:\n"),
    ("loadtick0_jovem", "24", 1,
     "\tvar bj: Dictionary = vb.call(\"plantar_boot\", int(da_jovem.get(\"tick\", 0)))\n",
     "\tvar bj: Dictionary = vb.call(\"plantar_boot\", 0)\n"),
    ("loadtick0_velho", "24", 1,
     "\tvar ba: Dictionary = va.call(\"plantar_boot\", int(da_velho.get(\"tick\", 0)))\n",
     "\tvar ba: Dictionary = va.call(\"plantar_boot\", 0)\n"),
    ("estagio0", "25", 1,
     "\t\tif int(veg.call(\"_estagio_da_idade\", sp, int(veg.call(\"age_at\", i)))) != st:\n",
     "\t\tif 0 != st:\n"),
    ("ripario", "26", 1,
     "\t\t\tif int(p[\"lamina\"][i]) != 1:\n",
     "\t\t\tif int(p[\"lamina\"][i]) != 3:\n"),
    ("sombraunida", "27", 1,
     "\tvar n_do_estado: int = int(p[\"n_sombra_topo_do_vizinho\"])\n",
     "\tvar n_do_estado: int = n_copa\n"),
    ("trifora", "28", 1,
     "\t\t\tand int(fx.call(\"_tri_de\", cru[\"mesh\"])) == int(pub_tri[k]):\n",
     "\t\t\tand int(fx.call(\"_tri_de\", cru[\"mesh\"])) + 1 == int(pub_tri[k]):\n"),
]


def main() -> int:
    with io.open(ORIGEM, "r", encoding="utf-8", newline="") as f:
        base = f.read()
    if "\r\n" in base:
        print("ERRO: o runner esta com CRLF; as ancoras usam LF")
        return 2
    saida = 0
    for nome, checagem, n_esperado, old, new in MUTANTES:
        achados = base.count(old)
        if achados != n_esperado:
            print("ERRO mutante %s: anchor encontrada %d vezes (esperado %d)" % (nome, achados, n_esperado))
            saida = 1
            continue
        mut = base.replace(old, new)
        dif = sum(1 for a, b in zip(base.split("\n"), mut.split("\n")) if a != b)
        if dif != n_esperado:
            print("ERRO mutante %s: diff de %d linhas (esperado %d)" % (nome, dif, n_esperado))
            saida = 1
            continue
        destino = os.path.join(RAIZ, ".tools", "_veg33_mut_%s.gd" % nome).replace("\\", "/")
        with io.open(destino, "w", encoding="utf-8", newline="") as f:
            f.write(mut)
        print("MUTANTE %s checagem=%s linhas_tocadas=%d bytes=%d arquivo=%s" % (
            nome, checagem, dif, len(mut), destino))
    return saida


if __name__ == "__main__":
    sys.exit(main())
