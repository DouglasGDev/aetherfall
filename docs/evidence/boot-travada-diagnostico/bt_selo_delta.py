import sys

# Une dois cortes do selo de evidencia pelo NOME da entrada, nao pelo texto da linha.
# A forma ingenua (grep -vFf novo velho) apaga toda linha cujo nome aparece na lista
# nova — inclusive readback.md, cujo hash necessariamente mudou — e o vazio que sobra
# e instrumento contando a si mesmo, nao testemunha.


def ler(p):
    d = {}
    for raw in open(p, "rb"):
        line = raw.decode("utf-8").rstrip("\r\n")
        if not line:
            continue
        h, n = line.split("*", 1)
        d[n] = h
    return d


velho = ler(sys.argv[1])
novo = ler(sys.argv[2])
novas = sorted(set(novo) - set(velho))
perdidas = sorted(set(velho) - set(novo))
movidas = sorted(n for n in set(velho) & set(novo) if velho[n] != novo[n])
intactas = sorted(n for n in set(velho) & set(novo) if velho[n] == novo[n])
print(f"entradas_velhas={len(velho)} entradas_novas={len(novo)}")
print(f"novas={len(novas)} perdidas={len(perdidas)} movidas={len(movidas)} intactas={len(intactas)}")
for n in novas:
    print(f"+ {n} {novo[n][:12]}")
for n in perdidas:
    print(f"- {n} {velho[n][:12]}")
for n in movidas:
    print(f"~ {n} {velho[n][:12]} -> {novo[n][:12]}")
