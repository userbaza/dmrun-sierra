# Вход на сервер BYOND под своим аккаунтом через клиент dmrun.
#
# Настоящий Dream Seeker на несколько секунд открывается на локальный адрес, сам берёт
# сертификат у BYOND и закрывается. С этим сертификатом dmrun заходит на сервер.
# Пароль и его хеш скрипт и dmrun не видят.
param(
    [string]$Server = 'byond://play.celadon.pro:1350',
    [int]$Port = 8384
)
$ErrorActionPreference = 'Stop'
$version = '0.4.0'
$bin = Join-Path $PSScriptRoot 'bin'
$logs = Join-Path $PSScriptRoot 'logs'
if ($Server -notlike 'byond://*') { $Server = "byond://$Server" }

function Stop-WithHint([string]$Text) {
    Write-Host $Text -ForegroundColor Yellow
    exit 1
}

$byond = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Dantom\BYOND' -ErrorAction SilentlyContinue).installpath
if (-not $byond) { $byond = "${env:ProgramFiles(x86)}\BYOND" }
$seeker = Join-Path $byond 'bin\dreamseeker.exe'
# Папку данных BYOND помнит сам, она не обязательно в «Документах»
$folders = @((Get-ItemProperty 'HKCU:\Software\Dantom\BYOND' -Name userpath -ErrorAction SilentlyContinue).userpath, (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'BYOND'))
$cauth = @($folders | Where-Object { $_ } | ForEach-Object { Join-Path $_ 'cfg\cauth.txt' } | Select-Object -Unique)

if (-not (Test-Path $seeker)) { Stop-WithHint "Не найден Dream Seeker ($seeker). Установи BYOND 516 с https://www.byond.com/download/" }
if (-not ($cauth | Where-Object { Test-Path $_ })) { Stop-WithHint "Нет файла $($cauth -join ' или '). Войди в аккаунт в обычном BYOND, зайди им один раз на сервер и повтори." }
if (-not (Test-Path "$env:SystemRoot\System32\vcruntime140_1.dll")) { Stop-WithHint 'Нужен Visual C++ x64: https://aka.ms/vs/17/release/vc_redist.x64.exe' }

# Чужие DMRUN_* не должны влиять на вход
Get-ChildItem Env: | Where-Object { $_.Name -like 'DMRUN_*' } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
$env:DMRUN_BYOND_SEEKER     = $seeker
$env:DMRUN_BYOND_CAUTH_FILE = $cauth -join ';'
$env:DMRUN_CACHE_DIR        = Join-Path $PSScriptRoot 'cache'
New-Item -ItemType Directory -Force $logs | Out-Null
Set-Content "$logs\version.txt" $version

$bridgeArgs = @('bridge', $Server, '--auth', 'seeker', '--bind', '127.0.0.1', '--http', $Port)
$bridge = Start-Process "$bin\dmrun.exe" -ArgumentList $bridgeArgs -WorkingDirectory $PSScriptRoot -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput "$logs\bridge.out" -RedirectStandardError "$logs\bridge.err"
try {
    Start-Sleep 2
    if ($bridge.HasExited) {
        Get-Content "$logs\bridge.err" -Encoding UTF8 -ErrorAction SilentlyContinue
        Stop-WithHint "Мост не запустился. Если порт $Port занят, укажи другой: connect.cmd -Port 8390"
    }
    Write-Host "dmrun для Сьерры $version. Сервер: $Server"
    Write-Host 'Открываю клиент. На несколько секунд появится и сам закроется Dream Seeker: это вход в BYOND.'
    Write-Host 'Закрой окно игры dmrun, и всё остановится.'
    Start-Process "$bin\dmrun-client.exe" -WorkingDirectory $PSScriptRoot -Wait `
        -ArgumentList '--connect', "http://127.0.0.1:$Port", '--game-window' `
        -RedirectStandardOutput "$logs\client.out" -RedirectStandardError "$logs\client.err"
}
finally {
    if (-not $bridge.HasExited) { Stop-Process -Id $bridge.Id -Force }
    Write-Host 'Мост остановлен.'
    $log = Get-Content "$logs\bridge.err" -Encoding UTF8 -ErrorAction SilentlyContinue | Where-Object { $_ -match '^\[(bridge|seeker)\]|denied|error' }
    if ($log) { Write-Host '--- журнал моста ---'; $log | Select-Object -Last 15 | ForEach-Object { Write-Host $_ } }
}
