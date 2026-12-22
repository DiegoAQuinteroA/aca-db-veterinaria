-- 6. Respaldo y recuperación ante fallas
-- NOTA: Ejecutar paso por paso (Ctrl + Enter). NO ejecutar todo el archivo junto.

-- ==================================================
-- PASO 1: VERIFICACIÓN PREVIA A LA FALLA
-- ==================================================
SELECT current_database() AS base_datos,
       current_user AS usuario,
       version() AS version_pg;

SELECT datname AS base_datos,
       pg_size_pretty(pg_database_size(datname)) AS tamano
FROM pg_database
WHERE datname = 'veterinaria';

-- Anotar la cantidad actual de citas (debe ser 1000)
SELECT count(*) AS total_citas_antes FROM "Cita";


-- ==================================================
-- PASO 2: SIMULACIÓN DE FALLA (SOLO SI YA TIENES UN .BACKUP)
-- ==================================================
DROP TABLE IF EXISTS "Cita" CASCADE;

-- Comprobar que la tabla ya no existe (debe dar error: relation "Cita" does not exist)
SELECT count(*) FROM "Cita";


-- ==================================================
-- PASO 3: VERIFICACIÓN DESPUÉS DE RESTAURAR CON pg_restore EN POWERSHELL
-- ==================================================
-- IMPORTANTE: para restaurar una copia mirar instrucciones en el README.md
-- Confirmar que volvieron los 1000 registros de Cita
SELECT count(*) AS total_citas_despues FROM "Cita";

-- Confirmar que también se restauró la relación con HistoriaClinica
SELECT count(*) AS historias_con_cita
FROM "HistoriaClinica" h
JOIN "Cita" c ON c.id_cita = h.id_cita;