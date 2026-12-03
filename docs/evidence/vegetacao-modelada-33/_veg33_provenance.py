"""Prova de proveniência da pauta 33: cada .glb instalado é byte a byte o membro do zip Kenney.

Sai a tabela que docs/vegetation-provenance.md publica: nome, tamanho, SHA-256 do arquivo no disco,
SHA-256 do membro dentro do zip e o veredito IGUAL/DIFERENTE. Nenhum hash é digitado à mão.
"""
import hashlib
import io
import os
import zipfile

ZIP = "C:/tmp/veg/kenney_nature-kit.zip"
DISK = "C:/Aetherfall/models/_veg32"

ESCOLHIDAS = [
    "grass_leafs.glb",
    "crops_leafsStageA.glb",
    "plant_flatTall.glb",
    "ground_grass.glb",
    "flower_redA.glb",
    "flower_yellowA.glb",
    "flower_purpleA.glb",
    "crops_bambooStageA.glb",
    "mushroom_tan.glb",
    "lily_small.glb",
    "plant_bushSmall.glb",
]


def sha(b):
    return hashlib.sha256(b).hexdigest()


z = zipfile.ZipFile(ZIP)
idx = {}
for n in z.namelist():
    base = n.replace("\\", "/").split("/")[-1]
    if base.endswith(".glb"):
        idx.setdefault(base, []).append(n)

print("zip_sha256=%s bytes=%d" % (sha(open(ZIP, "rb").read()), os.path.getsize(ZIP)))
print("zip_membros_glb=%d nomes_unicos=%d" % (
    len([n for n in z.namelist() if n.endswith(".glb")]), len(idx)))

tot = 0
ok = 0
for name in ESCOLHIDAS:
    p = os.path.join(DISK, name)
    with open(p, "rb") as f:
        disk_bytes = f.read()
    d = sha(disk_bytes)
    cands = idx.get(name, [])
    best = None
    for c in cands:
        info = z.getinfo(c)
        with z.open(c) as g:
            zb = g.read()
        if sha(zb) == d:
            best = (c, len(zb))
            break
    tot += 1
    if best:
        ok += 1
    print("%-28s bytes=%7d disk=%s zip=%s %s" % (
        name, len(disk_bytes), d[:16], best[0].replace("\\", "/") if best else "AUSENTE",
        "IGUAL" if best else "DIFERENTE"))
print("conferidas=%d iguais=%d" % (tot, ok))

lic = None
for n in z.namelist():
    if n.replace("\\", "/").split("/")[-1].lower() == "license.txt":
        lic = n
        break
print("license_membro=%s" % lic)
print(z.read(lic).decode("utf-8", "replace")[:400])
