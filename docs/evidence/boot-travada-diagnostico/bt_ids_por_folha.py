import re, sys

PAT = re.compile(r"^== (.+?) -- identificadores citados em backticks: (\d+)$")

def parse(p):
    folha = None
    d = {}
    for raw in open(p, "rb"):
        line = raw.decode("utf-8", "replace").rstrip("\r\n")
        m = PAT.match(line)
        if m:
            folha = m.group(1)
            d[folha] = [int(m.group(2)), []]
            continue
        if "AUSENTES" in line and folha:
            toks = [t.strip() for t in line.split(": ", 1)[1].split(",") if t.strip()]
            d[folha][1] = toks
    return d

a = parse(sys.argv[1])
b = parse(sys.argv[2])
tot_a = sum(v[0] for v in a.values())
tot_b = sum(v[0] for v in b.values())
aus_a = sum(len(v[1]) for v in a.values())
aus_b = sum(len(v[1]) for v in b.values())
print(f"folhas_a={len(a)} folhas_b={len(b)} citados_a={tot_a} citados_b={tot_b} "
      f"ausencias_a={aus_a} ausencias_b={aus_b}")
for f in sorted(set(a) | set(b)):
    va = a.get(f, [0, []])
    vb = b.get(f, [0, []])
    dc = vb[0] - va[0]
    da = len(vb[1]) - len(va[1])
    if dc or da:
        novos = sorted(set(vb[1]) - set(va[1]))
        sumidos = sorted(set(va[1]) - set(vb[1]))
        print(f"  {f}: citados {va[0]}->{vb[0]} ({dc:+d}) ausencias {len(va[1])}->{len(vb[1])} ({da:+d})")
        if novos: print(f"     novos[{len(novos)}]: {', '.join(novos)}")
        if sumidos: print(f"     sumidos[{len(sumidos)}]: {', '.join(sumidos)}")
