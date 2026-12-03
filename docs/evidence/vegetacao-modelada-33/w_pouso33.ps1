param(
  [Parameter(Mandatory=$true)][string]$arm,
  [Parameter(Mandatory=$true)][string]$argStr,
  [string]$runner = "tests\aether_reactions_test.gd",
  [string]$tag = "",
  [string]$wt = "C:\Aetherfall",
  [string]$dir = "C:\tmp\pouso33",
  [string]$sampler = "C:\Aetherfall\.qoder\worktrees\fase4b-22\tools\carga_por_janela.ps1",
  [int]$n = 110,
  [int]$timeoutSec = 290
)
# Motor do pouso da perna 33. Copia o contrato de w_pouso26.ps1 (med_run + watchdog externo +
# amostrador do #31 na mesma janela) com UMA diferenca, e ela e o furo #222: o carroimbo
# runner_md5 era o md5 de um caminho fixo, entao os dez bracos carimbavam o runner de reacoes
# e o md5 do runner julgado (o da vegetacao) nunca entrava no log. Aqui o caminho do runner e
# parametro por braco; a chave runner_md5 mantem o mesmo nome e o mesmo significado (md5 do
# arquivo que a corrida executa), so que agora aponta para o arquivo certo.
$godot = "C:\Aetherfall\.tools\Godot_v4.7.2-stable_win64_console.exe"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$log = Join-Path $dir "$arm`_runner.log"
$carga = Join-Path $dir "$arm`_carga.log"
foreach ($f in @($log, $carga)) { if (Test-Path $f) { Remove-Item $f -Force } }

$cmd = '-NoProfile -File "C:\Aetherfall\.tools\med_run.ps1" -Exe "' + $godot +
       '" -ArgStr "' + $argStr + '" -TimeoutSec ' + $timeoutSec +
       ' -Out "' + $log + '" -WorkDir "' + $wt + '"'
$launcher = Start-Process powershell -PassThru -WindowStyle Hidden -ArgumentList $cmd

Start-Sleep -Seconds 3
# A janela do amostrador e a mesma das pernas 26/30/30b: chamada mono-linha com a string ja
# montada (na forma de tres linhas o Start-Process devolveu $null e a corrida ficou sem
# testemunha -- debito do #31/#56) e o portador da ponta 4b, unico que conhece -pids. Em clone
# limpo o filtro por ExecutablePath e mudo por construcao (o exe mora em C:\Aetherfall\.tools e
# o --path da corrida e "."), entao o que pega o processo do engine e o -pids do #72.
$pids = @($launcher.Id)
foreach ($f in @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($launcher.Id)")) {
  $pids += [int]$f.ProcessId
  foreach ($g in @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($f.ProcessId)")) {
    $pids += [int]$g.ProcessId
  }
}
$scmd = '-NoProfile -File "' + $sampler + '" -n ' + $n + ' -step 1 -proj "' + $wt + '" -pids ' + ($pids -join ',')
$samp = Start-Process powershell -PassThru -WindowStyle Hidden -RedirectStandardOutput $carga -ArgumentList $scmd
if (-not $samp) { Write-Output "AMOSTRADOR_FALHOU_start_process $scmd" }

$launcher.WaitForExit()
if ($samp) { Stop-Process -Id $samp.Id -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 1

$cegas = 0
$comPid = 0
$total = 0
if (Test-Path $carga) {
  foreach ($ln in Get-Content $carga) {
    if ($ln -notmatch '^AMOSTRA t=\d') { continue }
    $total++
    if ($ln -match "sem-godot-no-projeto") { $cegas++ }
    elseif ($ln -match "pid=") { $comPid++ }
  }
}

$dll = $wt + '\native\af_mind\bin\af_mind.dll'
$stamp = @(
  "STAMP head=$(git -C $wt rev-parse HEAD)",
  "STAMP branch=$(git -C $wt rev-parse --abbrev-ref HEAD)",
  "STAMP src_tree=$(git -C $wt rev-parse HEAD:src)",
  "STAMP tests_tree=$(git -C $wt rev-parse HEAD:tests)",
  ("STAMP porcelain_src_tests=" + (@(git -C $wt status --porcelain -- src tests).Count)),
  ("STAMP runner=" + $runner),
  ("STAMP runner_md5=" + (Get-FileHash -Algorithm MD5 ($wt + '\' + $runner)).Hash.ToLower()),
  ("STAMP portador=" + $sampler),
  ("STAMP portador_md5=" + (Get-FileHash -Algorithm MD5 $sampler).Hash.ToLower()),
  ("STAMP pids_testemunha=" + ($pids -join ',')),
  ("STAMP dll=" + $(if (Test-Path $dll) { (Get-FileHash -Algorithm MD5 $dll).Hash.ToLower() } else { "ausente (furo #38: bin/ esta no .gitignore)" })),
  "STAMP comando=godot $argStr  wrapper=C:/Aetherfall/.tools/med_run.ps1  timeout_s=$timeoutSec  motor=w_pouso33.ps1",
  "STAMP relogio=MED_RUN imprime hora LOCAL; o amostrador imprime UTC -- limite do #58",
  "STAMP arm=$arm  tag=$tag  amostras_com_pid=$comPid  amostras_cegas=$cegas  amostras_totais=$total"
)
$body = @()
if (Test-Path $log) { $body = @(Get-Content $log) }
Set-Content -Path $log -Value ($stamp + $body) -Encoding UTF8
Write-Output "POUSO arm=$arm com_pid=$comPid cegas=$cegas tot=$total log=$log"
