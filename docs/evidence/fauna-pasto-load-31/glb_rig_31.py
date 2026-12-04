#!/usr/bin/env python
# Leitura do chunk JSON do .glb: skins, juntas e clipes existem no ARQUIVO, antes de qualquer
# material de engine. A casa publica "o coelho e procedural" a partir do codigo de
# src/rendering/animal_visual.gd, que decide por NOME de especie; esta folha confere a premissa
# contra o asset, porque o oposto (um coelho rigado ignorado) seria outro defeito e outra folha.
import json, struct, sys, hashlib, os

# O topo vem do proprio git, nao de contar dirname: tres niveis a partir desta folha caem em
# docs/, e o arquivo existiria em outra arvore da maquina sem que a folha reclamasse.
top = os.popen("git -C %s rev-parse --show-toplevel" % os.path.dirname(
    os.path.abspath(__file__)).replace("\\", "/")).read().strip()
repo = top.replace("\\", "/")
head = os.popen("git -C %s rev-parse HEAD" % repo).read().strip()
print("GLBRIG31 head=%s" % head)
total = {"rigados": 0, "crus": 0}
for kind in ["wolf", "rabbit", "deer"]:
    p = os.path.join(repo, "assets", "animals", kind + ".glb")
    d = open(p, "rb").read()
    magic, ver, length = struct.unpack("<III", d[0:12])
    ln, ty = struct.unpack("<II", d[12:20])
    if magic != 0x46546C67 or ty != 0x4E4F534A:
        print("GLBRIG31 kind=%s FALHA chunks=%08x/%08x" % (kind, magic, ty))
        sys.exit(2)
    j = json.loads(d[20:20 + ln].decode("utf-8"))
    skins = j.get("skins", [])
    anis = j.get("animations", [])
    joints = sum(len(s.get("joints", [])) for s in skins)
    names = sorted(set((a.get("name") or "").split("|")[-1] for a in anis))
    # Materiais entram no censo porque a sonda do engine imprimiu 12 blocoes de
    # "Parameter material is null" e a explicacao facil ("o .glb vem sem material") precisa
    # de testemunha no ARQUIVO, nao de adjetivo -- e ela sai falsa.
    mats = j.get("materials", [])
    prims = [p for m in j.get("meshes", []) for p in m.get("primitives", [])]
    sem_mat = sum(1 for p in prims if p.get("material") is None)
    rigado = 1 if (skins and anis) else 0
    total["rigados" if rigado else "crus"] += 1
    print("GLBRIG31 kind=%s magic=%s version=%d bytes=%d sha=%s" % (
        kind, "glTF", ver, len(d), hashlib.sha256(d).hexdigest()[:16]))
    print("GLBRIG31 kind=%s nodes=%d meshes=%d skins=%d joints=%d animations=%d rigado=%d" % (
        kind, len(j.get("nodes", [])), len(j.get("meshes", [])), len(skins), joints, len(anis), rigado))
    print("GLBRIG31 kind=%s materials=%d primitives=%d primit_sem_material=%d" % (
        kind, len(mats), len(prims), sem_mat))
    print("GLBRIG31 kind=%s clips=%s" % (kind, ",".join(names) if names else "(nenhum)"))
    print("GLBRIG31 kind=%s clips_no_arquivo=%d clips_unicos_sem_armature=%d" % (kind, len(anis), len(names)))
print("GLBRIG31 soma rigados=%d crus=%d" % (total["rigados"], total["crus"]))
