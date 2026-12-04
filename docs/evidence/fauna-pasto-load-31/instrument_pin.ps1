param(
  [Parameter(Mandatory=$true)][string]$sha
)
# SERIE do pin em CLONE LIMPO do merge --no-ff da feat/fauna-cadeia-alimentar-31 (pouso da 31).
# Copia o contrato do _pouso33_pin.ps1: mesmo motor (w_pouso33.ps1), mesma ordem, mesmos nomes de
# passo, o passo "import" frio na frente. Duas coisas sao propreas desta perna:
#   (1) o braco "fauna" entra na serie -- e o runner desta perna, com footer SEM segundos
#       ("%d checagens %d falhas %d/%d etapas concluidas"), entao o numero pineado e contagem +
#       exit code, nao tempo;
#   (2) o -runner por braco e o #222 ja pago pela 33 e aqui vale em dobro: sem ele os doze bracos
#       carimbariam o runner de reacoes e o md5 do fauna_world_test.gd julgado nunca entraria.
# O clone e C:\tmp\aetherfall-pin-31m (HEAD = $sha, o merge) importado FRIO antes de qualquer
# numero -- sem --import os class_name nao resolvem e a corrida mente (regra da casa). Nenhum
# arquivo da arvore primaria nem da worktree da 31 e tocado por esta serie.
$ErrorActionPreference = "Continue"
$wt  = "C:\tmp\aetherfall-pin-31m"
$dir = "C:\tmp\p31_pin"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$journal = Join-Path $dir "p31_pin_journal.log"
$tag = "pin31m-" + $sha.Substring(0, 7)

function Log($line) {
  $txt = ("[{0}] {1}" -f (Get-Date).ToString("HH:mm:ss"), $line)
  Write-Output $txt
  Add-Content -LiteralPath $journal -Value $txt -Encoding UTF8
}

function Passo($arm, $argStr, $runner, $n, $timeoutSec) {
  $out = Join-Path $dir ($arm + "_runner.log")
  if (Test-Path $out) { Remove-Item $out -Force }
  Log ("PASSO {0} inicio (timeout {1}s, amostras {2})" -f $arm, $timeoutSec, $n)
  & "C:\Aetherfall\.tools\w_pouso33.ps1" -arm $arm -argStr $argStr -runner $runner -tag $tag `
    -wt $wt -dir $dir -n $n -timeoutSec $timeoutSec | ForEach-Object { Log ("  " + $_) }
  $rodape = "(sem log)"
  if (Test-Path $out) { $rodape = (@(Get-Content -LiteralPath $out) | Where-Object { $_.Trim() -ne "" } | Select-Object -Last 1) }
  Log ("RODAPE {0}: {1}" -f $arm, $rodape)
}

Log "SERIE $tag comecou -- clone limpo de $sha (merge --no-ff da feat/fauna-cadeia-alimentar-31)"

Passo "import"    "--headless --path . --import"                                      "tests\smoke_test.gd"              60  420
Passo "fauna"     "--headless --path . --script res://tests/fauna_world_test.gd"      "tests\fauna_world_test.gd"       160 420
Passo "faunaitem" "--headless --path . --script res://tests/fauna_items_test.gd"      "tests\fauna_items_test.gd"        60 360
Passo "vegetacao" "--headless --path . --script res://tests/vegetation_world_test.gd" "tests\vegetation_world_test.gd" 160 420
Passo "suite"     "--headless --path . tests/smoke_test.tscn"                         "tests\smoke_test.gd"            160 480
Passo "reacoes"   "--headless --path . --script res://tests/aether_reactions_test.gd" "tests\aether_reactions_test.gd" 160 540
Passo "agua"      "--headless --path . --script res://tests/water_world_test.gd"      "tests\water_world_test.gd"      140 420
Passo "blocos"    "--headless --path . --script res://tests/block_physics_test.gd"    "tests\block_physics_test.gd"    100 420
Passo "bakeoffA"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=A" "tests\af_bakeoff.gd"             60 420
Passo "bakeoffC"  "--headless --path . --script res://tests/af_bakeoff.gd -- --arm=C" "tests\af_bakeoff.gd"             60 420
Passo "rng"       "--headless --path . --script res://tests/simulation_rng_test.gd"   "tests\simulation_rng_test.gd"    40 300
Passo "journal"   "--headless --path . --script res://tests/tick_journal_test.gd"     "tests\tick_journal_test.gd"      60 360
Passo "audio"     "--headless --path . --script res://tests/audio_test.gd"            "tests\audio_test.gd"             60 360

Log "SERIE $tag terminou"
