-- 7. Optimización y monitoreo

-- 1. Limpiar índice previo y actualizar estadísticas
DROP INDEX IF EXISTS idx_cita_fecha_estado;
ANALYZE "Cita";

-- 2. ANTES del índice: revisar el plan de ejecución (Seq Scan)
EXPLAIN ANALYZE
SELECT *
FROM "Cita"
WHERE fecha BETWEEN CURRENT_DATE + 1 AND CURRENT_DATE + 3
  AND estado = 'Programada';

-- 3. Crear índice compuesto para acelerar búsquedas por fecha y estado
CREATE INDEX idx_cita_fecha_estado ON "Cita" (fecha, estado);
ANALYZE "Cita";

-- 4. DESPUÉS del índice: comparar el plan y el tiempo (Index / Bitmap Index Scan)
EXPLAIN ANALYZE
SELECT *
FROM "Cita"
WHERE fecha BETWEEN CURRENT_DATE + 1 AND CURRENT_DATE + 3
  AND estado = 'Programada';

-- 5. Monitoreo: listar los índices creados en el esquema public
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- 6. Monitoreo: verificar cuántas veces se ha usado cada índice
SELECT
    relname AS tabla,
    indexrelname AS indice,
    idx_scan AS veces_usado,
    idx_tup_read AS filas_leidas,
    idx_tup_fetch AS filas_obtenidas
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;
