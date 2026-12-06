@echo off
setlocal

:: port-check.cmd <host> <port> [port ...]
:: port-check.cmd local [port]
::
:: Remote: is this TCP port reachable, and how long did the connect take?
:: ("is my server actually open to the internet?")
:: Local: what is listening on this PC, and which program owns it.
::
::   port-check play.myserver.com 30120 40120
::   port-check 192.168.1.20 22 80 443
::   port-check local
::   port-check local 3000

if "%~1"=="" goto usage
if /i "%~1"=="local" goto local
if "%~2"=="" goto usage

set "H=%~1"
set "PORTS=%*"
powershell -NoProfile -Command ^
  "$h = $env:H; $ports = @(($env:PORTS -split '\s+' | Select-Object -Skip 1) -match '^\d+$');" ^
  "try { $ip = [Net.Dns]::GetHostAddresses($h) | Select-Object -First 1; Write-Host ('  ' + $h + ' -> ' + $ip) } catch { Write-Host ('  cannot resolve ' + $h) -ForegroundColor Red; exit 2 };" ^
  "$bad = 0; foreach ($p in $ports) { $c = New-Object Net.Sockets.TcpClient; $sw = [Diagnostics.Stopwatch]::StartNew();" ^
  "  try { $ok = $c.ConnectAsync($ip, [int]$p).Wait(3000) } catch { $ok = $false }; $sw.Stop();" ^
  "  if ($ok -and $c.Connected) { Write-Host ('  {0,-6} open    {1} ms' -f $p, $sw.ElapsedMilliseconds) -ForegroundColor Green } else { $bad++; Write-Host ('  {0,-6} closed  (refused or no answer in 3 s)' -f $p) -ForegroundColor Red }; $c.Close() };" ^
  "exit [int]($bad -gt 0)"
exit /b %errorlevel%

:local
set "P=%~2"
powershell -NoProfile -Command ^
  "$procs = @{}; Get-Process | ForEach-Object { $procs[$_.Id] = $_.ProcessName };" ^
  "$l = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue; if ($env:P) { $l = $l | Where-Object LocalPort -eq ([int]$env:P) };" ^
  "$rows = @($l | ForEach-Object { [pscustomobject]@{ Proto='TCP'; Port=$_.LocalPort; Address=$_.LocalAddress; PID=$_.OwningProcess; Program=$procs[[int]$_.OwningProcess] } });" ^
  "if ($env:P) { $rows += @(Get-NetUDPEndpoint -LocalPort ([int]$env:P) -ErrorAction SilentlyContinue | ForEach-Object { [pscustomobject]@{ Proto='UDP'; Port=$_.LocalPort; Address=$_.LocalAddress; PID=$_.OwningProcess; Program=$procs[[int]$_.OwningProcess] } }) };" ^
  "if (-not $rows.Count) { Write-Host '  nothing is listening there'; exit 1 };" ^
  "$rows | Sort-Object Port, Proto -Unique | Format-Table -AutoSize | Out-String -Width 200 | Write-Host"
exit /b %errorlevel%

:usage
echo usage: %~n0 ^<host^> ^<port^> [port ...]
echo        %~n0 local [port]
exit /b 1
