# SERIE do pin em CLONE LIMPO do merge da feat/vegetacao-modelada-33 (pouso da 33).
# Copia o contrato do _pop30b_pin.ps1: mesmo motor, mesma ordem, mesmos nomes de passo, com o
# passo "import" frio na frente. A diferenca desta serie para a da 30b e uma, e ela e o #222
# pago: o motor e w_pouso33.ps1, que carrega o -runner de cada braco e imprime o md5 DELE,
# entao o STAMP do braco "vegetacao" traz o md5 do runner da vegetacao, nao o do de reacoes.
# O clone e C:\tmp\aetherfall-pin-33m (HEAD = dd33348, o merge --no-ff do pouso) importado FRIO
# antes de qualquer numero -- sem o --import os class_name nao resolvem e a corrida mente (regra
# da casa). A serie e clonada com --no-hardlinks e porcelain limpo: as arvores src/tests do clone
# sao as do merge (7b3d8860755a / 6a4731447fb0), entao o numero pineado vale por medicao nova.
# Nenhum arquivo da arvore primaria e tocado por esta serie.
$ErrorActionPreference = "Continue"
$wt  = "C:\tmp\aetherfall-pin-33m"
$dir = "C:\tmp\pouso33_pin"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$journal = Join-Path $dir "pouso33_pin_journal.log"

function Log($line) {
  $txt = ("[{0}] {1}" -f (Get-Date).ToString("HH:mm:ss"), $line)
  Write-Output $txt
  Add-Content -LiteralPath $journal -Value $txt -Encoding UTF8
}

function Passo($arm, $argStr, $runner, $n, $timeoutSec) {
  $out = Join-Path $dir ($arm + "_runner.log")
  if (Test-Path $out) { Remove-Item $out -Force }
  Log ("PASSO {0} inicio (timeout {1}s, amostras {2})" -f $arm, $timeoutSec, $n)
  & "C:\Aetherfall\.tools\w_pouso33.ps1" -arm $arm -argStr $argStr -runner $runner -tag "pin33m-dd33348" `
    -wt $wt -dir $dir -n $n -timeoutSec $timeoutSec | ForEach-Object { Log ("  " + $_) }
  $rodape = "(sem log)"
  if (Test-Path $out) { $rodape = (@(Get-Content -LiteralPath $out) | Where-Object { $_.Trim() -ne "" } | Select-Object -Last 1) }
  Log ("RODAPE {0}: {1}" -f $arm, $rodape)
}

Log "SERIE pin33m comecou -- clone limpo de dd33348 (merge --no-ff da feat/vegetacao-modelada-33)"

Passo "import"    "--headless --path . --import"                                     "tests\smoke_test.gd"             60  420
Passo "vegetacao" "--headless --path . --script res://tests/vegetation_world_test.gd" "tests\vegetation_world_test.gd" 160 420
Passo "suite"     "--headless --path . tests/smoke_test.tscn"                        "tests\smoke_test.gd"            160 480
Passo "reacoes"   "--headless --path . --script res://tests/aether_reactions_test.gd" "tests\aether_reactions_test.gd" 160 540
Passo "agua"      "--headless --path . --script res://tests/water_world_test.gd"      "tests\water_world_test.gd"      140 420
Passo "blocos"    "--headless --path . --script res://tests/block_physics_test.gd"    "tests\block_physics_test.gd"    100 420
Passo "bakeoffA"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=A" "tests\af_bakeoff.gd"             60 420
Passo "bakeoffC"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=C" "tests\af_bakeoff.gd"             60 420
Passo "rng"       "--headless --path . --script res://tests/simulation_rng_test.gd"   "tests\simulation_rng_test.gd"    40 300
Passo "journal"   "--headless --path . --script res://tests/tick_journal_test.gd"     "tests\tick_journal_test.gd"      60 360
Passo "audio"     "--headless --path . --script res://tests/audio_test.gd"            "tests\audio_test.gd"             60 360

Log "SERIE pin33m terminou"
