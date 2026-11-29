# Prepara la API y lanza GameZone en el dispositivo Android conectado.
# Uso: desde PowerShell,  .\tools\preparar_presentacion.ps1
$ErrorActionPreference = 'Stop'

$raiz = Split-Path -Parent $PSScriptRoot
$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$api = Join-Path $raiz 'api-mock'

if (-not (Test-Path $adb)) {
  throw "No se encontró adb en: $adb"
}

# 1. Levantar la API si no está corriendo (json-server escucha en 0.0.0.0:3000).
$apiActiva = $false
try {
  Invoke-WebRequest -UseBasicParsing 'http://localhost:3000/videojuegos' -TimeoutSec 2 | Out-Null
  $apiActiva = $true
} catch { }

if (-not $apiActiva) {
  Write-Host 'Levantando API mock...' -ForegroundColor Cyan
  Start-Process -FilePath 'npm.cmd' -ArgumentList 'run', 'start' `
    -WorkingDirectory $api -WindowStyle Minimized
  Start-Sleep -Seconds 4
}

# 2. Tomar el primer dispositivo Android disponible y redirigir el puerto.
$linea = & $adb devices | Select-String '\tdevice$' | Select-Object -First 1
if (-not $linea) {
  throw 'No hay dispositivo Android conectado. Activa la depuración USB y vuelve a intentar.'
}
$id = ($linea.ToString() -split '\s+')[0]
Write-Host "Dispositivo: $id" -ForegroundColor Cyan
& $adb -s $id reverse tcp:3000 tcp:3000 | Out-Null

# 3. Ejecutar la app. El dispositivo ve la API en http://localhost:3000.
Set-Location $raiz
Write-Host 'Ejecutando GameZone...' -ForegroundColor Cyan
flutter run -d $id --dart-define=API_BASE_URL=http://localhost:3000
