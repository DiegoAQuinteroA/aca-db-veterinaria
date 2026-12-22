-- ============================================================================
-- PARTE 2: MASIVOS DE CITAS, HISTORIAS, CONTROLES, INVENTARIO Y FACTURACIÓN
-- ============================================================================

-- 1. 1,000 CITAS NUEVAS (600 Atendidas, 250 Programadas, 150 Canceladas)
-- 600 Atendidas
INSERT INTO "Cita" (id_cita, fecha, hora, estado, id_mascota, id_veterinario, creado_en, actualizado_en)
SELECT
    gen_random_uuid(),
    CURRENT_DATE - (1 + floor(random()*365))::int,
    ('08:00'::time + ((floor(random()*18))::int * interval '30 minutes'))::time,
    'Atendida'::estado_cita,
    (SELECT id_mascota FROM "Mascota" ORDER BY random() LIMIT 1),
    (SELECT id_tercero FROM "PerfilVeterinario" ORDER BY random() LIMIT 1),
    now(),
    now()
FROM generate_series(1, 600);

-- 250 Programadas
INSERT INTO "Cita" (id_cita, fecha, hora, estado, id_mascota, id_veterinario, creado_en, actualizado_en)
SELECT
    gen_random_uuid(),
    CURRENT_DATE + (1 + floor(random()*60))::int,
    ('08:00'::time + ((floor(random()*18))::int * interval '30 minutes'))::time,
    'Programada'::estado_cita,
    (SELECT id_mascota FROM "Mascota" ORDER BY random() LIMIT 1),
    (SELECT id_tercero FROM "PerfilVeterinario" ORDER BY random() LIMIT 1),
    now(),
    now()
FROM generate_series(1, 250);

-- 150 Canceladas
INSERT INTO "Cita" (id_cita, fecha, hora, estado, id_mascota, id_veterinario, creado_en, actualizado_en)
SELECT
    gen_random_uuid(),
    CURRENT_DATE - (1 + floor(random()*180))::int,
    ('08:00'::time + ((floor(random()*18))::int * interval '30 minutes'))::time,
    'Cancelada'::estado_cita,
    (SELECT id_mascota FROM "Mascota" ORDER BY random() LIMIT 1),
    (SELECT id_tercero FROM "PerfilVeterinario" ORDER BY random() LIMIT 1),
    now(),
    now()
FROM generate_series(1, 150);


-- 2. HISTORIAS CLÍNICAS (solo para las citas 'Atendida' que aún no tienen historia)
INSERT INTO "HistoriaClinica" (
    id_historia, fecha, motivo, peso_kg, temperatura_c,
    frecuencia_cardiaca, frecuencia_respiratoria, diagnostico,
    tratamiento, observaciones, id_mascota, id_cita, id_veterinario,
    creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    c.fecha + c.hora,
    (ARRAY['Consulta general','Control de vacunación','Decaimiento e inapetencia','Problemas dermatológicos',
           'Control post-operatorio','Vomito y diarrea','Revisión de oído','Herida leve en pata',
           'Chequeo geriátrico','Control de peso'])[1 + (floor(random()*10))::int],
    ROUND((2.5 + random()*38)::numeric, 2),
    ROUND((37.5 + random()*2.5)::numeric, 1),
    (70 + floor(random()*70))::int,
    (18 + floor(random()*22))::int,
    (ARRAY['Paciente estable','Gastroenteritis leve','Dermatitis alérgica','Otitis externa',
           'Parásitos intestinales','Cuadro viral leve','Saludable - control anual','Infección urinaria'])[1 + (floor(random()*8))::int],
    (ARRAY['Control y seguimiento','Antibiótico oral cada 12h por 7 días','Dieta blanda e hidratación',
           'Aplicación de vacuna y reposo','Limpieza ótica diaria','Desparasitación interna y externa'])[1 + (floor(random()*6))::int],
    'Evolución favorable según revisión clínica',
    c.id_mascota,
    c.id_cita,
    c.id_veterinario,
    now(),
    now()
FROM "Cita" c
LEFT JOIN "HistoriaClinica" h ON h.id_cita = c.id_cita
WHERE c.estado = 'Atendida' AND h.id_historia IS NULL;


-- 3. CONTROLES (asociados a las historias que aún no tienen control)
INSERT INTO "Control" (
    id_control, tipo, fecha_aplicacion, proxima_fecha,
    observaciones, id_mascota, id_producto, id_historia
)
SELECT
    gen_random_uuid(),
    CASE
        WHEN random() < 0.35 THEN 'Vacuna'
        WHEN random() < 0.65 THEN 'Desparasitacion'
        WHEN random() < 0.90 THEN 'Tratamiento'
        ELSE 'Bano'
    END::tipo_control,
    h.fecha::date,
    h.fecha::date + (30 + floor(random()*330))::int,
    'Control realizado correctamente',
    h.id_mascota,
    (SELECT id_producto FROM "Producto" ORDER BY random() LIMIT 1),
    h.id_historia
FROM "HistoriaClinica" h
LEFT JOIN "Control" ct ON ct.id_historia = h.id_historia
WHERE ct.id_control IS NULL;


-- 4. 1,000 MOVIMIENTOS DE INVENTARIO
INSERT INTO "MovimientoInventario" (
    id_movimiento, fecha, tipo, cantidad, costo_unitario,
    observacion, id_producto, id_tercero_responsable
)
SELECT
    gen_random_uuid(),
    now() - ((random()*365)::int * interval '1 day'),
    CASE
        WHEN random() < 0.30 THEN 'Entrada_Compra'
        WHEN random() < 0.70 THEN 'Salida_Venta'
        WHEN random() < 0.90 THEN 'Salida_Control'
        ELSE 'Ajuste_Inventario'
    END::tipo_movimiento,
    (1 + floor(random()*25))::int,
    ROUND((1000 + random()*85000)::numeric, 2),
    'Movimiento masivo generado por sistema',
    (SELECT id_producto FROM "Producto" ORDER BY random() LIMIT 1),
    (SELECT id_tercero FROM "Tercero" ORDER BY random() LIMIT 1)
FROM generate_series(1, 1000);


-- 5. 600 FACTURAS NUEVAS (FAC-01000 a FAC-01599)
INSERT INTO "Factura" (
    id_factura, numero_referencia, fecha, metodo_pago, estado_pago,
    subtotal, impuesto_total, descuento, total,
    id_cliente, id_cajero, creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    'FAC-' || LPAD((999 + g)::text, 5, '0'),
    now() - ((random()*365)::int * interval '1 day'),
    CASE
        WHEN random() < 0.35 THEN 'Efectivo'
        WHEN random() < 0.65 THEN 'Tarjeta'
        WHEN random() < 0.90 THEN 'Transferencia'
        ELSE 'Otro'
    END::metodo_pago,
    CASE
        WHEN random() < 0.85 THEN 'Pagada'
        WHEN random() < 0.95 THEN 'Pendiente'
        ELSE 'Anulada'
    END::estado_pago,
    0, 0, 0, 0,
    (
        SELECT tr.id_tercero
        FROM "TerceroRol" tr
        WHERE tr.rol = 'Cliente'
        ORDER BY random()
        LIMIT 1
    ),
    (
        SELECT id_tercero
        FROM "PerfilVeterinario"
        ORDER BY random()
        LIMIT 1
    ),
    now(),
    now()
FROM generate_series(1, 600) g;


-- 6. DETALLES DE FACTURA (2 a 3 productos por cada nueva factura sin detalles)
INSERT INTO "DetalleFactura" (
    id_detalle, id_factura, id_producto, descripcion, cantidad,
    precio_unitario, costo_unitario_snapshot, impuesto_linea, descuento_linea
)
SELECT
    gen_random_uuid(),
    f.id_factura,
    p.id_producto,
    p.nombre,
    (1 + floor(random()*4))::int,
    p.precio_venta,
    p.precio_compra,
    ROUND((p.precio_venta * (p.porcentaje_iva / 100.0))::numeric, 2),
    0
FROM (
    SELECT fac.id_factura
    FROM "Factura" fac
    LEFT JOIN "DetalleFactura" df ON df.id_factura = fac.id_factura
    WHERE df.id_detalle IS NULL
) f
CROSS JOIN LATERAL (
    SELECT *
    FROM "Producto"
    ORDER BY random()
    LIMIT (2 + floor(random()*2))::int
) p;


-- 7. ACTUALIZAR TOTALES DE FACTURA
UPDATE "Factura" f
SET
    subtotal = x.subtotal,
    impuesto_total = x.impuesto,
    total = x.subtotal + x.impuesto - f.descuento
FROM (
    SELECT
        id_factura,
        SUM(precio_unitario * cantidad) AS subtotal,
        SUM(impuesto_linea * cantidad) AS impuesto
    FROM "DetalleFactura"
    GROUP BY id_factura
) x
WHERE f.id_factura = x.id_factura;