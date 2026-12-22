-- Diagnóstico de rendimiento, almacenamiento, logs y mantenimiento

-- 1. Tamaño total de la base de datos veterinaria
SELECT pg_size_pretty(pg_database_size(current_database())) AS tamano_bd;

-- 2. Tamaño detallado de cada tabla (datos + índices)
SELECT
    relname AS tabla,
    pg_size_pretty(pg_total_relation_size(relid)) AS tamano_total,
    pg_size_pretty(pg_relation_size(relid)) AS solo_datos,
    pg_size_pretty(pg_total_relation_size(relid) - pg_relation_size(relid)) AS indices
FROM pg_catalog.pg_statio_user_tables
ORDER BY pg_total_relation_size(relid) DESC;

-- 3. Configuración de logs y directorios del servidor
SHOW logging_collector;
SHOW data_directory;
SHOW log_directory;
SHOW log_statement;

-- 4. Espacio ocupado por el WAL (requiere rol superusuario: admindb)
SELECT pg_size_pretty(sum(size)) AS tamano_wal
FROM pg_ls_waldir();

-- 5. Buffer Cache Hit Ratio por tablas (uso de memoria RAM vs disco)
SELECT
    SUM(heap_blks_read) AS lecturas_disco,
    SUM(heap_blks_hit)  AS lecturas_ram,
    ROUND(
        100.0 * SUM(heap_blks_hit) / NULLIF(SUM(heap_blks_hit) + SUM(heap_blks_read), 0),
        2
    ) AS hit_ratio_pct
FROM pg_statio_user_tables;

-- 6. Resumen general de la base de datos
SELECT
    datname AS base_datos,
    numbackends AS sesiones_activas,
    xact_commit AS transacciones_commit,
    xact_rollback AS transacciones_rollback,
    blks_hit AS lecturas_ram_cache,
    blks_read AS lecturas_disco,
    ROUND(
        100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0),
        2
    ) AS porcentaje_cache_hit
FROM pg_stat_database
WHERE datname = 'veterinaria';

-- 7. Mantenimiento manual
-- NOTA: Ejecutar estas 3 sentencias UNA POR UNA (Ctrl + Enter) con Auto-Commit activo en DBeaver.
VACUUM ANALYZE;
REINDEX DATABASE veterinaria;
CHECKPOINT;