-- Verificación rápida de los datos cargados en todas las tablas

-- Muestras de 10 registros por tabla principal
SELECT * FROM "Tercero" LIMIT 10;
SELECT * FROM "TerceroRol" LIMIT 10;
SELECT * FROM "PerfilVeterinario" LIMIT 10;
SELECT * FROM "Mascota" LIMIT 10;
SELECT * FROM "Producto" LIMIT 10;

-- Verificar relación Mascota - Cliente
SELECT m.nombre AS mascota, m.especie, t.nombre, t.apellido
FROM "Mascota" m
JOIN "Tercero" t ON m.id_cliente = t.id_tercero
LIMIT 15;

-- Distribución por tipo de persona, rol y estado de cita
SELECT tipo_persona, COUNT(*) AS total
FROM "Tercero"
GROUP BY tipo_persona;

SELECT rol, COUNT(*) AS total
FROM "TerceroRol"
GROUP BY rol
ORDER BY rol;

SELECT estado, COUNT(*) AS total
FROM "Cita"
GROUP BY estado
ORDER BY estado;

-- Conteo total de todas las tablas en un solo resultado
SELECT 'Tercero'              AS tabla, COUNT(*) AS registros FROM "Tercero"              -- 525
UNION ALL
SELECT 'TerceroRol',                    COUNT(*) FROM "TerceroRol"                       -- 525
UNION ALL
SELECT 'PerfilVeterinario',             COUNT(*) FROM "PerfilVeterinario"                -- 10
UNION ALL
SELECT 'Mascota',                       COUNT(*) FROM "Mascota"                          -- 700
UNION ALL
SELECT 'Producto',                      COUNT(*) FROM "Producto"                         -- 80
UNION ALL
SELECT 'Cita',                          COUNT(*) FROM "Cita"                             -- 1000
UNION ALL
SELECT 'HistoriaClinica',               COUNT(*) FROM "HistoriaClinica"                  -- 600
UNION ALL
SELECT 'Control',                       COUNT(*) FROM "Control"                          -- 600
UNION ALL
SELECT 'MovimientoInventario',          COUNT(*) FROM "MovimientoInventario"             -- 1000
UNION ALL
SELECT 'Factura',                       COUNT(*) FROM "Factura"                          -- 600
UNION ALL
SELECT 'DetalleFactura',                COUNT(*) FROM "DetalleFactura";                  -- ~1500