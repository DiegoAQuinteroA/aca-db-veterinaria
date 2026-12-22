# ============================================================
# INSTALADOR AUTOMÁTICO - PROYECTO ACA BD VETERINARIA
# ============================================================

Write-Host "=== Iniciando instalación de ACA-DB Veterinaria ===" -ForegroundColor Cyan

# 1. Crear estructura de carpetas en Documentos del usuario actual
$documentosDir = [Environment]::GetFolderPath("MyDocuments")
$baseDir       = Join-Path $documentosDir "aca-db-respaldoVeterinaria"
$respaldosDir  = Join-Path $baseDir "Respaldos"
$scriptsDir    = Join-Path $baseDir "Scripts"
$reportesDir   = Join-Path $baseDir "Reportes"
$logsDir       = Join-Path $baseDir "Logs"

foreach ($carpeta in @($respaldosDir, $scriptsDir, $reportesDir, $logsDir)) {
    New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
}
Write-Host "[OK] Carpetas creadas en: $baseDir" -ForegroundColor Green

# 2. Copiar el script respaldo_veterinaria.ps1 a la carpeta Scripts
$scriptOrigen  = Join-Path $PSScriptRoot "scripts\respaldo_veterinaria.ps1"
$scriptDestino = Join-Path $scriptsDir "respaldo_veterinaria.ps1"

if (-not (Test-Path $scriptOrigen)) {
    Write-Host "[ERROR] No se encontró: $scriptOrigen" -ForegroundColor Red
    exit 1
}
Copy-Item -Path $scriptOrigen -Destination $scriptDestino -Force
Write-Host "[OK] Script copiado en: $scriptDestino" -ForegroundColor Green

# 3. Verificar Docker y levantar el contenedor (crea tablas y carga datos)
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Docker Desktop no está abierto. Ábrelo e intenta de nuevo." -ForegroundColor Red
    exit 1
}

Write-Host "Levantando contenedor PostgreSQL y cargando base de datos..." -ForegroundColor Yellow
Push-Location $PSScriptRoot
docker compose up -d
$dockerExit = $LASTEXITCODE
Pop-Location

if ($dockerExit -ne 0) {
    Write-Host "[ERROR] Falló 'docker compose up -d'." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Contenedor 'aca-db-veterinaria' iniciado correctamente." -ForegroundColor Green

# 4. Registrar la tarea en el Programador de Tareas de Windows (todos los días a las 8:00 PM)
$nombreTarea = "Respaldo_DB_Veterinaria_Docker"
try {
    $accion        = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptDestino`""
    $disparador    = New-ScheduledTaskTrigger -Daily -At 8:00PM
    $configuracion = New-ScheduledTaskSettingsSet -StartWhenAvailable

    Register-ScheduledTask -TaskName $nombreTarea `
                           -Action $accion `
                           -Trigger $disparador `
                           -Settings $configuracion `
                           -Description "Respaldo automático diario de PostgreSQL en Docker (Veterinaria)" `
                           -Force | Out-Null

    Write-Host "[OK] Tarea programada '$nombreTarea' registrada (diaria a las 8:00 PM)." -ForegroundColor Green
} catch {
    Write-Host "[AVISO] No se pudo crear la tarea programada. Ejecuta 'instalar.bat' como Administrador." -ForegroundColor Yellow
}

Write-Host "`n=== INSTALACIÓN COMPLETADA ===" -ForegroundColor Cyan
Write-Host "Para probar la tarea ahora mismo ejecuta en PowerShell:" -ForegroundColor White
Write-Host "  Start-ScheduledTask -TaskName `"$nombreTarea`"" -ForegroundColor Gray
Write-Host "Para revisar los logs:" -ForegroundColor White
Write-Host "  Get-Content `"$logsDir\mantenimiento.log`" -Tail 15" -ForegroundColor Gray