"""Prova de proveniência **da instalação** (pauta 33 §2 item 1): os onze `.glb` que entraram em
`assets/vegetation/` são byte a byte o membro do zip Kenney, cada um com o `.import` ao lado.

É a irmã do `_veg33_provenance.py`, com duas diferenças medidas e não cosméticas:

1. o alvo é o caminho **rastreado** (`assets/vegetation/`), não o banco gitignored de onde a pauta
   copiou — `_veg33_load.gd:20-21` já declarava que "quando o asset for instalado, a checagem de gate
   do jogo passa a ler o caminho rastreado e esta folha vira testemunha do instrumento";
2. o `License.txt` sai **inteiro**: a folha anterior imprimia `[:400]` de 611 bytes, então a
   testemunha arquivada cortava justamente a metade de baixo do texto de licença. Nenhum hash desta
   corrida é digitado à mão, e a tabela sai já em Markdown para `docs/vegetation-provenance.md`.

O exit é **1** se algum arquivo divergir do membro, se faltar `.import` ao lado de algum `.glb`, ou se
o SHA-256 do zip não bater no publicado pela pauta 33 §1. Rodar:

    python docs/evidence/vegetacao-modelada-33/_veg33_instala.py
"""
import hashlib
import os
import sys
import zipfile

RAIZ = os.path.dirname(os.path.abspath(__file__)) + "/../../.."
DISK = os.path.join(RAIZ, "assets", "vegetation").replace("\\", "/")
ZIP = "C:/tmp/veg/kenney_nature-kit.zip"
ZIP_SHA = "fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d"
ZIP_BYTES = 10537521

# Mesma ordem da tabela APELA de `_veg33_load.gd` e da tabela de espécies do §9 da pauta.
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


falhas = []

if not os.path.isfile(ZIP):
    print("ZIP_AUSENTE=%s" % ZIP)
    print("sem a fonte não há prova de proveniência; nada é alegado por memória")
    sys.exit(1)

zbytes = open(ZIP, "rb").read()
zsha = sha(zbytes)
print("zip_sha256=%s bytes=%d" % (zsha, len(zbytes)))
if zsha != ZIP_SHA or len(zbytes) != ZIP_BYTES:
    falhas.append("zip nao bate com o publicado na pauta 33")

z = zipfile.ZipFile(ZIP)
glb = [n for n in z.namelist() if n.replace("\\", "/").lower().endswith(".glb")]
idx = {}
for n in glb:
    idx.setdefault(n.replace("\\", "/").split("/")[-1], []).append(n)
print("zip_membros_glb=%d nomes_unicos=%d" % (len(glb), len(idx)))

tot = ok = 0
kb_soma = 0
for name in ESCOLHIDAS:
    p = "{}/{}".format(DISK, name)
    if not os.path.isfile(p):
        falhas.append("arquivo ausente: %s" % p)
        print("| %s | **AUSENTE** | | | |" % name)
        continue
    disk_bytes = open(p, "rb").read()
    d = sha(disk_bytes)
    kb_soma += len(disk_bytes)
    lado = p + ".import"
    com_import = os.path.isfile(lado)
    if not com_import:
        falhas.append(".import ausente: %s" % lado)
    achado = None
    for c in idx.get(name, []):
        with z.open(c) as g:
            if sha(g.read()) == d:
                achado = c.replace("\\", "/")
                break
    tot += 1
    if achado:
        ok += 1
    else:
        falhas.append("hash nao casa com membro do zip: %s" % name)
    print("| `%s` | %d | `%s` | %s | %s |" % (
        name, len(disk_bytes), d,
        "sim" if com_import else "**NAO**",
        "IGUAL" if achado else "**DIFERENTE**"))
print("I11 conferidas=%d iguais=%d com_import=%s bytes_soma=%d" % (
    tot, ok, "11/11" if not any(".import" in f for f in falhas) else "<11", kb_soma))

lic = None
for n in z.namelist():
    if n.replace("\\", "/").split("/")[-1].lower() == "license.txt":
        lic = n
        break
lb = z.read(lic)
print("license_membro=%s bytes=%d sha256=%s cr=%d lf=%d" % (
    lic, len(lb), sha(lb), lb.count(13), lb.count(10)))
print("---LICENSE_CRUA_INTEIRA---")
sys.stdout.write(lb.decode("utf-8", "replace"))
print("---FIM---")

if tot != 11 or ok != 11:
    falhas.append("conferidas=%d iguais=%d, esperado 11/11" % (tot, ok))
if falhas:
    print("VEREDITO=FALHO")
    for f in falhas:
        print("  - %s" % f)
    sys.exit(1)
print("VEREDITO=OK")
sys.exit(0)
