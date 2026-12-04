# SERIE da sonda de BOOT (`.tools/boot_hitch.tscn`) — a queixa do dono: "ao carregar o game, da umas travadas".
#
# Por que um driver em vez de chamar o engine a mao: o contrato da casa exige que toda corrida
# de timing tenha (a) watchdog externo — uma sonda que nao parseia nunca chega no `_ready` e o
# orphan queima um nucleo por horas, e foi exatamente assim que o pid 44092 desta mesa nasceu;
# (b) testemunha de janela do #31 ao lado, porque a resposta PC x codigo nao mora no log da sonda;
# (c) STAMP com head/arvores/md5 do portador, porque numero sem revisao e hipotese (#6, #243).
#
# Diferenca honesta declarada: o concorrente ABAIXO (a suíte headless de outra mao, pendurada
# desde 01:39) nao foi morto — nao e nosso. Entao esta serie vale como ATRIBUICAO (qual braco
# trava, em que quadro, com qual testemunha causal) e o par A/B e valido porque os dois correm na
# MESMA janela sob o MESMO concorrente; ela nao vale como veredito de teto de timing (#60/#31).
$ErrorActionPreference = "Continue"
$wt = "C:\Aetherfall"
$dir = "C:\tmp\bh_boot"
$godot = "C:\Aetherfall\.tools\Godot_v4.7.2-stable_win64_console.exe"
$sampler = "C:\Aetherfall\tools\carga_por_janela.ps1"
$medrun = "C:\Aetherfall\.tools\med_run.ps1"
$probe = "C:\Aetherfall\.tools\boot_hitch.gd"
$scene = "C:\Aetherfall\.tools\boot_hitch.tscn"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$journal = Join-Path $dir "bh_journal.log"

function Log($line) {
  $txt = ("[{0} local | {1} utc] {2}" -f (Get-Date).ToString("HH:mm:ss"),
    (Get-Date).ToUniversalTime().ToString("HH:mm:ss"), $line)
  Write-Output $txt
  Add-Content -LiteralPath $journal -Value $txt -Encoding UTF8
}

function Roda($arm, $argStr, $n, $timeoutSec) {
  $log = Join-Path $dir ("bh_" + $arm + ".log")
  $err = Join-Path $dir ("bh_" + $arm + "_stderr.log")
  $carga = Join-Path $dir ("bh_" + $arm + "_carga.log")
  foreach ($f in @($log, $err, $carga)) { if (Test-Path $f) { Remove-Item $f -Force } }
  Log ("PASSO {0} inicio  args={1}  timeout={2}s  amostras={3}" -f $arm, $argStr, $timeoutSec, $n)

  $cmd = '-NoProfile -File "' + $medrun + '" -Exe "' + $godot + '" -ArgStr "' + $argStr +
         '" -TimeoutSec ' + $timeoutSec + ' -Out "' + $log + '" -Err "' + $err +
         '" -WorkDir "' + $wt + '"'
  $launcher = Start-Process powershell -PassThru -WindowStyle Hidden -ArgumentList $cmd
  Start-Sleep -Seconds 2
  $scmd = '-NoProfile -File "' + $sampler + '" -n ' + $n + ' -step 1 -proj "' + $wt + '"'
  $samp = Start-Process powershell -PassThru -WindowStyle Hidden -RedirectStandardOutput $carga -ArgumentList $scmd
  if (-not $samp) { Log "AMOSTRADOR_FALHOU_start_process (o #31 sem par)" }

  $launcher.WaitForExit()
  if ($samp) { Stop-Process -Id $samp.Id -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Seconds 1

  $comPid = 0; $cegas = 0; $total = 0
  if (Test-Path $carga) {
    foreach ($ln in Get-Content $carga) {
      if ($ln -notmatch '^AMOSTRA t=\d') { continue }
      $total++
      if ($ln -match "sem-godot-no-projeto") { $cegas++ }
      elseif ($ln -match "pid=") { $comPid++ }
    }
  }
  $dll = $wt + '\native\af_mind\bin\af_mind.dll'
  $gguf = $wt + '\models\qwen3.5-4b-q4_k_m.gguf'
  # O concorrente nomeado dentro de CADA log (regra do #31: a janela e parte do numero).
  $conc = ""
  foreach ($g in @(Get-CimInstance Win32_Process -Filter "Name like '%odot%'")) {
    if ($g.ProcessId -ne $launcher.Id) {
      $pr = Get-Process -Id $g.ProcessId -ErrorAction SilentlyContinue
      $cpu = if ($pr) { [math]::Round($pr.CPU, 1) } else { "?" }
      $rss = if ($pr) { [math]::Round($pr.WorkingSet64 / 1MB, 1) } else { "?" }
      $conc += " [pid=$($g.ProcessId) cpu_s=$cpu rss_mb=$rss inicio=$($g.CreationDate.ToString('HH:mm:ss'))]"
    }
  }
  if ($conc -eq "") { $conc = " [nenhum]" }
  $stamp = @(
    "STAMP head=$(git -C $wt rev-parse HEAD)",
    "STAMP branch=$(git -C $wt rev-parse --abbrev-ref HEAD)",
    "STAMP src_tree=$(git -C $wt rev-parse HEAD:src)",
    "STAMP tests_tree=$(git -C $wt rev-parse HEAD:tests)",
    ("STAMP porcelain_src_tests=" + (@(git -C $wt status --porcelain -- src tests).Count)),
    "STAMP probe_md5=$((Get-FileHash -Algorithm MD5 $probe).Hash.ToLower())",
    "STAMP cena_md5=$((Get-FileHash -Algorithm MD5 $scene).Hash.ToLower())",
    ("STAMP dll=" + $(if (Test-Path $dll) { (Get-FileHash -Algorithm MD5 $dll).Hash.ToLower() } else { "ausente" })),
    ("STAMP gguf=" + $(if (Test-Path $gguf) { (Get-Item $gguf).Length } else { "ausente" })),
    "STAMP portador=$sampler  portador_md5=$((Get-FileHash -Algorithm MD5 $sampler).Hash.ToLower())",
    "STAMP wrapper=$medrun  timeout_s=$timeoutSec  driver=_bh_serie.ps1",
    "STAMP concorrente_vivo_na_janela=$conc",
    "STAMP relogio=MED_RUN imprime hora LOCAL; o amostrador imprime UTC; esta folha imprime as duas (#58)",
    "STAMP arm=$arm  amostras_com_pid=$comPid  amostras_cegas=$cegas  amostras_totais=$total",
    "STAMP valor=ATRIBUICAO com concorrente nomeado; nao veredito de teto (#60/#31)"
  )
  $body = @()
  if (Test-Path $log) { $body = @(Get-Content $log) }
  Set-Content -Path $log -Value ($stamp + $body) -Encoding UTF8
  $errs = 0
  if (Test-Path $err) { $errs = @(Get-Content $err | Where-Object { $_ -match 'SCRIPT ERROR|SHADER ERROR' }).Count }
  $rodape = "(sem log)"
  if (Test-Path $log) {
    $rodape = (@(Get-Content $log) | Where-Object { $_.Trim() -ne "" } | Select-Object -Last 2) -join "  ||  "
  }
  Log ("RODAPE {0}: {1}" -f $arm, $rodape)
  Log ("ERROS {0}: script/shader no stderr = {1}  stderr_bytes = {2}" -f $arm, $errs,
    $(if (Test-Path $err) { (Get-Item $err).Length } else { "sem arquivo" }))
}

Log "SERIE boot_hitch comecou (bracos: A llm ligada, B llm desligada, A2 repeticao do A)"
Roda "A_llm"  '--path . .tools/boot_hitch.tscn -- --seconds=40' 200 200
Roda "B_sem"  '--path . .tools/boot_hitch.tscn -- --seconds=40 --llm=off' 160 160
Roda "A2_llm" '--path . .tools/boot_hitch.tscn -- --seconds=40' 200 200
Log "SERIE boot_hitch terminou  dir=$dir"
