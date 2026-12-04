#!/bin/sh
# Conferencia por byte da licenca da fauna (mandato 8). O hash esperado NAO e digitado
# aqui: ele e lido da tabela de THIRD_PARTY_LICENSES.md, que e arquivo rastreado. Assim a
# regua prova a alegacao do documento e nao uma copia de cabeca, e e o mesmo formato que a
# perna 33 usou para a flora (comparar o disco com a folha de proveniencia, nao com o log).
#
# O aggregate sai relendo as proprias linhas porque o `while` de um pipe roda em subshell:
# contador dentro do laco nao sobrevive ao laco.
repo="$(git -C "$(dirname "$0")/../../.." rev-parse --show-toplevel 2>/dev/null)"
cd "$repo" || exit 2
doc=THIRD_PARTY_LICENSES.md
head_sha=$(git rev-parse HEAD)
linhas=$(mktemp)
trap 'rm -f "$linhas"' EXIT

printf 'LICAO31 head=%s\n' "$head_sha"
printf 'LICAO31 fonte_do_hash_esperado=%s (tabela "De onde veio a arte")\n' "$doc"

grep '^| `assets/animals/' "$doc" | tr -d '\r' | while IFS='|' read -r _ arquivo autoria licenca sha _rest; do
	arquivo=$(printf '%s' "$arquivo" | sed -e 's/^ *//' -e 's/ *$//' -e 's/`//g')
	licenca=$(printf '%s' "$licenca" | sed -e 's/^ *//' -e 's/ *$//')
	sha=$(printf '%s' "$sha" | sed -e 's/^ *//' -e 's/`//g' -e 's/^ *//' -e 's/ *$//')
	[ -f "$arquivo" ] || { printf 'LICAO31 FALTA %s\n' "$arquivo"; continue; }
	real=$(sha256sum --binary "$arquivo" | cut -d' ' -f1)
	blobo=$(git cat-file blob "HEAD:$arquivo" | sha256sum --binary | cut -d' ' -f1)
	b_disco=$(stat -c '%s' "$arquivo")
	b_git=$(git cat-file -s "HEAD:$arquivo")
	same=0; [ "$real" = "$sha" ] && same=1
	same_git=0; [ "$blobo" = "$sha" ] && same_git=1
	same_b=0; [ "$b_disco" = "$b_git" ] && same_b=1
	printf 'LICAO31 %s licenca=%s esperado=%s disco=%s git=%s\n' \
		"$(basename "$arquivo")" "$licenca" "$(printf '%s' "$sha" | cut -c1-16)" \
		"$(printf '%s' "$real" | cut -c1-16)" "$(printf '%s' "$blobo" | cut -c1-16)"
	printf 'LICAO31 %s hash_completo_disco=%s\n' "$(basename "$arquivo")" "$real"
	printf 'LICAO31 %s bytes_disco=%s bytes_git=%s\n' "$(basename "$arquivo")" "$b_disco" "$b_git"
	printf 'LICAO31 %s igual_disco=%s igual_git=%s bytes_batem=%s\n' \
		"$(basename "$arquivo")" "$same" "$same_git" "$same_b"
done | tee "$linhas"

printf 'LICAO31 soma conferidas=%s igual_disco=%s igual_git=%s bytes_batem=%s FALTA=%s\n' \
	"$(grep -c 'igual_disco=' "$linhas")" \
	"$(grep -c 'igual_disco=1' "$linhas")" \
	"$(grep -c 'igual_git=1' "$linhas")" \
	"$(grep -c 'bytes_batem=1' "$linhas")" \
	"$(grep -c 'LICAO31 FALTA' "$linhas")"
