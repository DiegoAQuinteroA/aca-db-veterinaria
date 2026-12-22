# ============================================================
# SCRIPT DE MANTENIMIENTO Y RESPALDO AUTOMÁTICO - VETERINARIA
# ============================================================

# --- CONFIGURACIÓN DINÁMICA (FUNCIONA EN CUALQUIER PC) ---
$documentosDir  = [Environment]::GetFolderPath("MyDocuments")
$baseDir        = Join-Path $documentosDir "aca-db-respaldoVeterinaria"
$respaldosDir   = Join-Path $baseDir "Respaldos"
$reportesDir    = Join-Path $baseDir "Reportes"
$logsDir        = Join-Path $baseDir "Logs"

$contenedor     = "aca-db-veterinaria"
$dbUser         = "admindb"
$dbName         = "veterinaria"
$diasRetencion  = 7   # Conservar respaldos de los últimos 7 días

# Asegurar que las carpetas existan
New-Item -ItemType Directory -Force -Path $respaldosDir | Out-Null
New-Item -ItemType Directory -Force -Path $reportesDir | Out-Null
New-Item -ItemType Directory -Force -Path $logsDir | Out-Null

# Nombres con fecha y hora
$fechaHora      = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$nombreArchivo  = "${dbName}_${fechaHora}.backup"
$rutaTempDocker = "/tmp/$nombreArchivo"
$rutaDestinoWin = Join-Path $respaldosDir $nombreArchivo
$reporteFile    = Join-Path $reportesDir "reporte_${fechaHora}.txt"
$logFile        = Join-Path $logsDir "mantenimiento.log"

# Función para escribir en el log y mostrar en consola
function Registrar-Log {
    param([string]$Mensaje, [string]$Nivel = "INFO")
    $marcaTiempo = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $linea = "[$marcaTiempo] [$Nivel] $Mensaje"
    Add-Content -Path $logFile -Value $linea -Encoding UTF8
    Write-Host $linea
}

Registrar-Log "=== INICIO DE MANTENIMIENTO Y RESPALDO: $dbName ==="

# 1. Comprobar que Docker está funcionando
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Registrar-Log "Docker no está en ejecución o no responde." "ERROR"
    exit 1
}
Registrar-Log "Docker está activo y respondiendo."

# 2. Verificar que el contenedor PostgreSQL está activo
$estadoContenedor = docker inspect -f "{{.State.Running}}" $contenedor 2>$null
if ($estadoContenedor -ne "true") {
    Registrar-Log "El contenedor '$contenedor' no está en ejecución." "ERROR"
    exit 1
}
Registrar-Log "Contenedor '$contenedor' confirmado como activo."

# 3. Mantenimiento preventivo (VACUUM ANALYZE)
Registrar-Log "Ejecutando VACUUM ANALYZE en '$dbName'..."
docker exec -u postgres $contenedor psql -U $dbUser -d $dbName -c "VACUUM ANALYZE;" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Registrar-Log "Advertencia: VACUUM ANALYZE reportó un error." "WARN"
} else {
    Registrar-Log "VACUUM ANALYZE completado correctamente."
}

# 4. Crear el respaldo lógico dentro del contenedor
Registrar-Log "Generando respaldo lógico con pg_dump..."
docker exec -u postgres $contenedor pg_dump -U $dbUser -d $dbName -Fc -f $rutaTempDocker 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Registrar-Log "Falló pg_dump al crear el respaldo." "ERROR"
    exit 1
}

# 5. Verificar la estructura del respaldo antes de copiarlo
docker exec -u postgres $contenedor pg_restore --list $rutaTempDocker > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Registrar-Log "El respaldo generado no es válido (falló pg_restore --list)." "ERROR"
    docker exec -u postgres $contenedor rm -f $rutaTempDocker | Out-Null
    exit 1
}
Registrar-Log "Estructura del respaldo verificada correctamente con pg_restore."

# 6. Copiar el respaldo a Windows y limpiar el temporal en Docker
docker cp "${contenedor}:${rutaTempDocker}" $rutaDestinoWin 2>&1 | Out-Null
$copyExit = $LASTEXITCODE
docker exec -u postgres $contenedor rm -f $rutaTempDocker | Out-Null

if ($copyExit -ne 0 -or -not (Test-Path $rutaDestinoWin)) {
    Registrar-Log "Error al copiar el respaldo hacia Windows ($rutaDestinoWin)." "ERROR"
    exit 1
}

$tamanoKB = [math]::Round((Get-Item $rutaDestinoWin).Length / 1KB, 2)
Registrar-Log "Respaldo guardado en Windows: $nombreArchivo ($tamanoKB KB)."

# 7. Generar reporte rápido de estado en la carpeta Reportes
$consultaReporte = @"
SELECT
    current_database() AS base_datos,
    pg_size_pretty(pg_database_size(current_database())) AS tamano_bd,
    numbackends AS sesiones_activas,
    ROUND(100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0), 2) AS cache_hit_pct
FROM pg_stat_database
WHERE datname = current_database();
"@
$resultadoReporte = docker exec -u postgres $contenedor psql -U $dbUser -d $dbName -c $consultaReporte 2>&1
$resultadoReporte | Out-File -FilePath $reporteFile -Encoding UTF8
Registrar-Log "Reporte de estado guardado en: $reporteFile"

# 8. Administrar la conservación de respaldos antiguos
$fechaLimite = (Get-Date).AddDays(-$diasRetencion)
$antiguos = Get-ChildItem -Path $respaldosDir -Filter "${dbName}_*.backup" | Where-Object { $_.LastWriteTime -lt $fechaLimite }

foreach ($archivo in $antiguos) {
    Remove-Item -Path $archivo.FullName -Force
    Registrar-Log "Respaldo antiguo eliminado (>$diasRetencion días): $($archivo.Name)"
}
Registrar-Log "Control de retención completado (política: $diasRetencion días)."
Registrar-Log "=== MANTENIMIENTO FINALIZADO CON ÉXITO ==="