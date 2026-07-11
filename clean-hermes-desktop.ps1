<#
.SYNOPSIS
Clean reset script for Hermes Desktop on Windows.
#>

$ErrorActionPreference = 'Stop'

Write-Host "[1/4] Closing Hermes Desktop app..." -ForegroundColor Cyan
# Try graceful shutdown via the desktop app quit flow if possible
$desktopPath = 'C:\Users\Marti\AppData\Local\hermes\hermes-agent\apps\desktop\release\win-unpacked\Hermes.exe'
if (Test-Path $desktopPath) {
    Stop-Process -Name 'Hermes' -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    $still = Get-Process -Name 'Hermes' -ErrorAction SilentlyContinue
    if ($still) {
        Write-Host "Hermes.exe still running after graceful stop; forcing..." -ForegroundColor Yellow
        Stop-Process -Name 'Hermes' -Force
        Start-Sleep -Seconds 2
    }
} else {
    Write-Host "Desktop app path not found. Skipping direct quit." -ForegroundColor Yellow
}

Write-Host "[2/4] Cleaning up Hermes backend/worker processes..." -ForegroundColor Cyan
$names = @('python', 'node', 'hermes')
foreach ($name in $names) {
    $procs = Get-Process -Name $name -ErrorAction SilentlyContinue
    foreach ($p in $procs) {
        # Heuristic: only stop if command line includes hermes/agent path
        try {
            $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId = $($p.Id)").CommandLine
            if ($cmd -match 'hermes-agent|hermes\\apps\\desktop|hermes\\serve|C:\\\\Users\\\\Marti\\\\AppData\\\\Local\\\\hermes') {
                Write-Host "Stopping PID $($p.Id) ($name) ..." -ForegroundColor DarkGray
                Stop-Process -Id $p.Id -Force
            }
        } catch {
            # skip processes we can't inspect
        }
    }
}
Start-Sleep -Seconds 2

Write-Host "[3/4] Clearing local Hermes desktop/runtime state..." -ForegroundColor Cyan
$statePaths = @(
    'C:\Users\Marti\AppData\Local\hermes\desktop-state',
    'C:\Users\Marti\AppData\Local\hermes\runtime',
    'C:\Users\Marti\AppData\Local\hermes\.desktop'
)
foreach ($path in $statePaths) {
    if (Test-Path $path) {
        Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Removed: $path" -ForegroundColor DarkGray
    }
}

# Free localhost ports Hermes desktop typically binds
Write-Host "[4/4] Ensuring Hermes-related localhost ports are free..." -ForegroundColor Cyan
$portPatterns = @(54349, 59930, 60040, 56759, 55960, 54369, 60067, 64329, 56475, 62242, 64328)
foreach ($port in $portPatterns) {
    $conns = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    foreach ($c in $conns) {
        if ($c.State -eq 'Listen') {
            $p = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
            $name = if ($p) { $p.ProcessName } else { 'unknown' }
            Write-Host "Closing port $port owned by $name (PID $($c.OwningProcess))" -ForegroundColor Yellow
            Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "`nClean reset complete. Restarting Hermes Desktop..." -ForegroundColor Green
Start-Process -FilePath 'hermes' -ArgumentList 'desktop'
