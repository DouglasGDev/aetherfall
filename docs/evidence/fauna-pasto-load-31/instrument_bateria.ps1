# SERIE da ponta da branch feat/fauna-cadeia-alimentar-31, no WORKTREE .qoder/worktrees/fauna-31.
# Ordem, nomes de passo e timeouts copiados de _pouso33_ponta.ps1 (acréscimo: o braço "fauna",
# runner próprio da perna), para os rodapes das duas pernas serem comparaveis braco a braco.
# Diferenca honesta declarada no STAMP: o carro-imagem e o da 33 (w_pouso33.ps1), que passa o
# -runner por braco (furo #222 pago la) e o portador com -pids -- obrigatorio aqui porque o exe
# mora na arvore primaria e o --path da corrida e o worktree, entao o filtro por ExecutablePath
# fica mudo e quem pega o processo do engine e o -pids do #72.
$ErrorActionPreference = "Continue"
$wt  = "C:\Aetherfall\.qoder\worktrees\fauna-31"
$dir = "C:\tmp\p31_ponta"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$journal = Join-Path $dir "p31_ponta_journal.log"

function Log($line) {
  $txt = ("[{0}] {1}" -f (Get-Date).ToString("HH:mm:ss"), $line)
  Write-Output $txt
  Add-Content -LiteralPath $journal -Value $txt -Encoding UTF8
}

function Passo($arm, $argStr, $runner, $n, $timeoutSec) {
  $out = Join-Path $dir ($arm + "_runner.log")
  if (Test-Path $out) { Remove-Item $out -Force }
  Log ("PASSO {0} inicio (timeout {1}s, amostras {2})" -f $arm, $timeoutSec, $n)
  & "C:\Aetherfall\.tools\w_pouso33.ps1" -arm $arm -argStr $argStr -runner $runner -tag "ponta-ae9833f" `
    -wt $wt -dir $dir -n $n -timeoutSec $timeoutSec | ForEach-Object { Log ("  " + $_) }
  $rodape = "(sem log)"
  if (Test-Path $out) { $rodape = (@(Get-Content -LiteralPath $out) | Where-Object { $_.Trim() -ne "" } | Select-Object -Last 1) }
  Log ("RODAPE {0}: {1}" -f $arm, $rodape)
}

Log "SERIE ponta comecou -- feat/fauna-cadeia-alimentar-31 ae9833f (worktree fauna-31, src/tests limpos)"

Passo "vegetacao" "--headless --path . --script res://tests/vegetation_world_test.gd" "tests\vegetation_world_test.gd" 160 420
Passo "suite"     "--headless --path . tests/smoke_test.tscn"                         "tests\smoke_test.gd"            160 480
Passo "reacoes"   "--headless --path . --script res://tests/aether_reactions_test.gd" "tests\aether_reactions_test.gd" 160 540
Passo "fauna"     "--headless --path . --script res://tests/fauna_world_test.gd"      "tests\fauna_world_test.gd"       60 300
Passo "agua"      "--headless --path . --script res://tests/water_world_test.gd"      "tests\water_world_test.gd"      140 420
Passo "blocos"    "--headless --path . --script res://tests/block_physics_test.gd"    "tests\block_physics_test.gd"    100 420
Passo "bakeoffA"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=A" "tests\af_bakeoff.gd"             60 420
Passo "bakeoffC"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=C" "tests\af_bakeoff.gd"             60 420
Passo "rng"       "--headless --path . --script res://tests/simulation_rng_test.gd"   "tests\simulation_rng_test.gd"    40 300
Passo "journal"   "--headless --path . --script res://tests/tick_journal_test.gd"     "tests\tick_journal_test.gd"      60 360
Passo "audio"     "--headless --path . --script res://tests/audio_test.gd"            "tests\audio_test.gd"             60 360

Log "SERIE ponta terminou"
