-- 3. Recursos de la base de datos: tablespaces, datafiles y tamaños

-- 1. Ver los tablespaces existentes y su ubicación física
SELECT
    spcname AS tablespace,
    COALESCE(NULLIF(pg_tablespace_location(oid), ''), 'Ruta por defecto (data_directory)') AS ubicacion
FROM pg_tablespace;

-- 2. Ver el directorio físico base donde PostgreSQL guarda los datos
-- docker exec aca-db-veterinaria ls -la /var/lib/postgresql/data
SHOW data_directory;

-- 3. Ver el datafile físico de cada tabla en disco
SELECT
    relname AS tabla,
    pg_relation_filepath(oid) AS ruta_datafile
FROM pg_class
WHERE relkind = 'r'
  AND relnamespace = 'public'::regnamespace
ORDER BY relname;

-- 4. Ver el tamaño total de la base de datos 'veterinaria'
SELECT
    datname AS base_datos,
    pg_size_pretty(pg_database_size(datname)) AS tamano
FROM pg_database
WHERE datname = 'veterinaria';

-- 5. Ver el tamaño que ocupa cada tabla en disco (datos + índices)
SELECT
    relname AS tabla,
    pg_size_pretty(pg_total_relation_size(relid)) AS tamano_total
FROM pg_catalog.pg_statio_user_tables
ORDER BY pg_total_relation_size(relid) DESC;