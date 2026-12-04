$wt = "C:\Aetherfall"
$arm = "gate38_c39_green_pos"
$runner = "tests\vegetation_world_test.gd"
$godot = "C:\Aetherfall\.tools\Godot_v4.7.2-stable_win64_console.exe"
$dir = "C:\Aetherfall\docs\evidence\flora-aquatica-sem-colisao-38"
$log = Join-Path $dir "$arm.log"
$err = Join-Path $dir "$arm.stderr.log"
$carga = Join-Path $dir "$arm.carga.log"
$argStr = '--headless --path . --script res://tests/vegetation_world_test.gd'

# Guarda de janela: medicao de tempo nao divide a mesa com carga alheia (registro de
# 2026-11-25 (2)). Um PID do projeto vivo aqui e o numero sai sem leitura.
$vivos = @(Get-CimInstance Win32_Process -Filter "Name like '%odot%'")
$noProj = @($vivos | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($wt.Replace('/','\').TrimEnd('\')) }).Count
if ($vivos.Count -gt 0) {
  Write-Output "JANELA_OCUPADA godot_vivos=$($vivos.Count) no_projeto=$noProj"
  foreach ($v in $vivos) { Write-Output ("  pid=" + $v.ProcessId + " cmd=" + $v.CommandLine) }
  exit 3
}
Write-Output "JANELA_LIVRE godot_vivos=0 no_projeto=$noProj"

foreach ($f in @($log, $err, $carga)) { if (Test-Path $f) { Remove-Item $f -Force } }

$cmd = '-NoProfile -File "C:\Aetherfall\.tools\med_run.ps1" -Exe "' + $godot +
       '" -ArgStr "' + $argStr + '" -TimeoutSec 290 -Out "' + $log +
       '" -Err "' + $err + '" -WorkDir "' + $wt + '"'
$launcher = Start-Process powershell -PassThru -WindowStyle Hidden -ArgumentList $cmd

Start-Sleep -Seconds 3
$pids = @($launcher.Id)
foreach ($f in @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($launcher.Id)")) {
  $pids += [int]$f.ProcessId
  foreach ($g in @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($f.ProcessId)")) {
    $pids += [int]$g.ProcessId
  }
}
$samp = Start-Process powershell -PassThru -WindowStyle Hidden -RedirectStandardOutput $carga -ArgumentList (
  '-NoProfile -File "C:\Aetherfall\tools\carga_por_janela.ps1" -n 90 -step 1 -proj "' + $wt + '" -pids ' + ($pids -join ','))
if (-not $samp) { Write-Output "AMOSTRADOR_FALHOU" }

$launcher.WaitForExit()
if ($samp) { Stop-Process -Id $samp.Id -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 1

$cegas = 0; $comPid = 0; $total = 0
if (Test-Path $carga) {
  foreach ($ln in Get-Content $carga) {
    if ($ln -notmatch '^AMOSTRA t=\d') { continue }
    $total++
    if ($ln -match "sem-godot-no-projeto") { $cegas++ }
    elseif ($ln -match "pid=") { $comPid++ }
  }
}

$sout = @(if (Test-Path $log) { Get-Content $log } else { @() })
$veredito = ($sout | Where-Object { $_ -match '^\d+ checagens \d+ falhas' } | Select-Object -Last 1)
$serr = @(if (Test-Path $err) { Get-Content $err } else { @() })
$scriptErr = @($serr | Where-Object { $_ -match 'SCRIPT ERROR' }).Count + @($sout | Where-Object { $_ -match 'SCRIPT ERROR' }).Count
$shaderErr = @($sout | Where-Object { $_ -match '^SHADER ERROR' }).Count
$import = @(if (Test-Path "$wt\.godot\imported") { Get-ChildItem "$wt\.godot\imported" } else { @() }).Count
$dll = "$wt\native\af_mind\bin\af_mind.dll"

$stamp = @(
  "MED_RUN=$arm",
  ("inicio_local=" + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')),
  ("head=" + (git -C $wt rev-parse HEAD)),
  ("branch=" + (git -C $wt rev-parse --abbrev-ref HEAD)),
  ("src_tree=" + (git -C $wt rev-parse HEAD:src)),
  ("tests_tree=" + (git -C $wt rev-parse HEAD:tests)),
  ("porcelain_src_tests=" + (@(git -C $wt status --porcelain -- src tests).Count)),
  ("porcelain_lista=" + ((git -C $wt status --porcelain -- src tests) -join ' | ')),
  ("runner=" + $runner),
  ("runner_md5=" + (Get-FileHash -Algorithm MD5 "$wt\$runner").Hash.ToLower()),
  ("veg_md5=" + (Get-FileHash -Algorithm MD5 "$wt\src\world\vegetation.gd").Hash.ToLower()),
  ("main_md5=" + (Get-FileHash -Algorithm MD5 "$wt\src\main.gd").Hash.ToLower()),
  ("imported_arquivos=$import"),
  ("dll=" + $(if (Test-Path $dll) { (Get-FileHash -Algorithm MD5 $dll).Hash.ToLower() } else { "ausente (furo #38: bin/ esta no .gitignore)" })),
  ("amostras_com_pid=$comPid amostras_cegas=$cegas amostras_totais=$total"),
  ("script_error=$scriptErr shader_error=$shaderErr"),
  ("veredito=$veredito"),
  "comando=godot $argStr  wrapper=C:/Aetherfall/.tools/med_run.ps1  motor=C:/Aetherfall/.tools/_p38_greenpos.ps1",
  "relogio=MED_RUN imprime hora LOCAL; o amostrador imprime UTC -- limite do #58"
)
$code = "-"; $dec = "-"
foreach ($ln in $sout) {
  if ($ln -match 'decorrido_s=([0-9,.]+)\s+exit=(-?\d+)') { $dec = $Matches[1]; $code = $Matches[2] }
}
Set-Content -Path (Join-Path $dir "stamp_green_pos.txt") -Value ($stamp + @("exit_engine=$code", "decorrido_s=$dec")) -Encoding UTF8
# O carimbo vai a CABECA e o veredito a RODAPE, como no log pareado (gate38_c39_green.log):
# o rodape com contagem, falhas, segundos e codigo e o contrato desta casa (#307).
Set-Content -Path $log -Value ($stamp + $sout + @("exit_engine=$code", "decorrido_s=$dec")) -Encoding UTF8
Write-Output (($stamp + @("exit_engine=$code", "decorrido_s=$dec", "log=$log")) -join "`r`n")
