#!/usr/bin/env bash
# Bateria do gate da 33: verde, braço da árvore antes da perna, e os doze mutantes — serial, com o
# STAMP da revisão dentro de cada log (o #58: o relógio é local, o vínculo é o HEAD + as árvores).
set -u
cd /c/Aetherfall
BIN=.tools/Godot_v4.7.2-stable_win64_console.exe
HEAD=$(git rev-parse --short=9 HEAD)
SRC=$(git rev-parse HEAD:src)
TES=$(git rev-parse HEAD:tests)
MD5=$(md5sum tests/vegetation_world_test.gd | cut -d' ' -f1)
PORC=$(git status --porcelain -- src tests | wc -l)
stamp() {
  printf 'STAMP gate33 fase=%s head=%s src_tree=%s tests_tree=%s runner_md5=%s porcelain_src_tests=%s hora_local=%s\n' \
    "$1" "$HEAD" "${SRC:0:12}" "${TES:0:12}" "$MD5" "$PORC" "$(date '+%Y-%m-%d %H:%M:%S')"
}
run() {
  local nome=$1; local alvo=$2; local saida=$3
  stamp "$nome" > "$saida"
  timeout 400 $BIN --headless --path . --script "$alvo" >> "$saida" 2>&1
  echo "== $nome rc=$? se=$(grep -c 'SCRIPT ERROR' "$saida") falhas=$(grep -c '^FALHA' "$saida") :: $(tail -1 "$saida")"
}
run verde res://tests/vegetation_world_test.gd .tools/_gate33_36_verde.log
( cd /c/tmp/veg33-pre && stamp pre33 > /c/Aetherfall/.tools/_gate33_pre33.log && \
  timeout 400 /c/Aetherfall/$BIN --headless --path . --script res://tests/vegetation_world_test.gd \
  >> /c/Aetherfall/.tools/_gate33_pre33.log 2>&1; \
  echo "== pre33 rc=$? se=$(grep -c 'SCRIPT ERROR' /c/Aetherfall/.tools/_gate33_pre33.log) :: $(tail -1 /c/Aetherfall/.tools/_gate33_pre33.log)" )
for m in byteflip quad semoffset teto4096 ramsemcustom coron loadtick0_jovem loadtick0_velho estagio0 ripario sombraunida trivelho; do
  run mut_$m res://.tools/_veg33_mut_$m.gd .tools/_gate33_mut_$m.log
done
