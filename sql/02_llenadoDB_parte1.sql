-- ============================================================================
-- PARTE 1: MASIVOS DE TERCEROS, ROLES, VETERINARIOS, MASCOTAS Y PRODUCTOS
-- ============================================================================

-- 1. 500 CLIENTES NUEVOS (identificacion: 100100 - 100599)
INSERT INTO "Tercero" (
    id_tercero, tipo_persona, tipo_identificacion, identificacion,
    nombre, apellido, telefono, correo, direccion, ciudad, notas,
    activo, creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    'Natural'::tipo_persona,
    'CC'::tipo_identificacion,
    (100100 + g)::text,
    (ARRAY['Juan','María','Carlos','Ana','Luis','Beatriz','Pedro','Laura','Jorge','Natalia',
           'Miguel','Paula','Ricardo','Andrea','Camilo','Daniela','Oscar','Patricia','Fernando','Valentina',
           'Mateo','Sofía','Santiago','Camila','Sebastián','Isabella','Alejandro','Mariana','David','Gabriela'])[1 + (floor(random()*30))::int],
    (ARRAY['Pérez','Gómez','Rodríguez','Martínez','Vargas','Rojas','Moreno','Sánchez','Ramírez','Díaz',
           'Castro','Herrera','Ortega','Muñoz','Guerra','Silva','León','Cruz','Torres','Ríos',
           'López','González','Hernández','García','Mendoza','Suárez','Navarro','Vega','Pineda','Molina'])[1 + (floor(random()*30))::int],
    '3' || (10 + floor(random()*15))::int::text || LPAD((floor(random()*10000000))::int::text, 7, '0'),
    'cliente' || (100100 + g)::text || '@email.com',
    (ARRAY['Calle ','Carrera ','Avenida '])[1 + (floor(random()*3))::int] || (1 + floor(random()*40))::int || ' #' || (1 + floor(random()*30))::int || '-' || (1 + floor(random()*99))::int,
    (ARRAY['La Plata','Neiva','Pitalito','Garzón','Paicol','Tesalia','Nátaga','Inzá'])[1 + (floor(random()*8))::int],
    CASE WHEN random() < 0.2 THEN 'Cliente frecuente' ELSE '' END,
    true,
    now() - ((random()*365)::int * interval '1 day'),
    now()
FROM generate_series(0, 499) g;

-- Asignar Rol 'Cliente' a los nuevos clientes
INSERT INTO "TerceroRol" (id_tercero_rol, id_tercero, rol)
SELECT gen_random_uuid(), id_tercero, 'Cliente'::nombre_rol
FROM "Tercero"
WHERE identificacion BETWEEN '100100' AND '100599'
ON CONFLICT ("id_tercero", "rol") DO NOTHING;


-- 2. 10 VETERINARIOS NUEVOS (identificacion: 200010 - 200019)
INSERT INTO "Tercero" (
    id_tercero, tipo_persona, tipo_identificacion, identificacion,
    nombre, apellido, telefono, correo, direccion, ciudad, notas,
    activo, creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    'Natural'::tipo_persona,
    'CC'::tipo_identificacion,
    (200010 + g)::text,
    (ARRAY['Julián','Diana','Sebastián','Valeria','Esteban','Lorena','Héctor','Mónica','Tomás','Claudía'])[g + 1],
    (ARRAY['Salazar','Benítez','Cárdenas','Ospina','Restrepo','Escobar','Valencia','Bermúdez','Montoya','Quintero'])[g + 1],
    '310' || LPAD((2000010 + g)::text, 7, '0'),
    'vet' || (200010 + g)::text || '@vet.com',
    'Centro',
    'La Plata',
    'Veterinario',
    true,
    now(),
    now()
FROM generate_series(0, 9) g;

INSERT INTO "TerceroRol" (id_tercero_rol, id_tercero, rol)
SELECT gen_random_uuid(), id_tercero, 'Veterinario'::nombre_rol
FROM "Tercero"
WHERE identificacion BETWEEN '200010' AND '200019'
ON CONFLICT ("id_tercero", "rol") DO NOTHING;

INSERT INTO "PerfilVeterinario" (id_tercero, especialidad, registro_profesional)
SELECT
    id_tercero,
    (ARRAY['Medicina General','Cirugía','Dermatología','Cardiología','Medicina Felina',
           'Traumatología','Oftalmología','Reproducción','Urgencias','Ecografía'])[1 + (ROW_NUMBER() OVER () - 1) % 10],
    'MV-' || identificacion
FROM "Tercero"
WHERE identificacion BETWEEN '200010' AND '200019'
ON CONFLICT (id_tercero) DO NOTHING;


-- 3. 15 PROVEEDORES NUEVOS (identificacion: 900010 - 900024)
INSERT INTO "Tercero" (
    id_tercero, tipo_persona, tipo_identificacion, identificacion,
    nombre, apellido, telefono, correo, direccion, ciudad, notas,
    activo, creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    'Juridica'::tipo_persona,
    'NIT'::tipo_identificacion,
    (900010 + g)::text,
    'Distribuidora Vet ' || (ARRAY['Andina','Del Sur','ProVet','FarmaPet','NutriCan','BioMed','ZooLife','SaludAnimal','HuilaVet','TotalPet','CarePlus','VetMed','AgriPet','EcoVet','VitaPet'])[g + 1],
    '',
    '320' || LPAD((9000010 + g)::text, 7, '0'),
    'contacto@proveedor' || (900010 + g)::text || '.com',
    'Zona Industrial',
    (ARRAY['Bogotá','Medellín','Cali','Neiva','Ibagué'])[1 + (floor(random()*5))::int],
    'Proveedor',
    true,
    now(),
    now()
FROM generate_series(0, 14) g;

INSERT INTO "TerceroRol" (id_tercero_rol, id_tercero, rol)
SELECT gen_random_uuid(), id_tercero, 'Proveedor'::nombre_rol
FROM "Tercero"
WHERE identificacion BETWEEN '900010' AND '900024'
ON CONFLICT ("id_tercero", "rol") DO NOTHING;


-- 4. 700 MASCOTAS NUEVAS (microchip: MC1000 - MC1699)
INSERT INTO "Mascota" (
    id_mascota, nombre, especie, raza, sexo, fecha_nacimiento,
    esterilizado, microchip, activo, id_cliente, creado_en, actualizado_en
)
SELECT
    gen_random_uuid(),
    (ARRAY['Luna','Max','Rocky','Nala','Simba','Milo','Coco','Tom','Lola','Zeus',
           'Mia','Thor','Kiara','Bruno','Pelusa','Toby','Canela','Lucas','Daisy','Oreo',
           'Kira','Leo','Bobby','Michi','Rex','Nina','Bolt','Firulais','Moka','Sam',
           'Misu','Benji','Garfield','Candy','Tigre','Akira','Koko','Balto','Copito','Apolo'])[1 + (floor(random()*40))::int],
    e.especie,
    CASE
        WHEN e.especie = 'Perro' THEN
            (ARRAY['Labrador','Golden Retriever','Pastor Alemán','Beagle','Poodle','Bulldog Francés','Rottweiler','Husky Siberiano','Criollo','Chihuahua','Pincher','Dálmata'])[1 + (floor(random()*12))::int]
        ELSE
            (ARRAY['Siamés','Persa','Angora','Maine Coon','Bengalí','Criollo','Azul Ruso','Ragdoll'])[1 + (floor(random()*8))::int]
    END,
    CASE WHEN random() < 0.5 THEN 'Macho' ELSE 'Hembra' END,
    CURRENT_DATE - (90 + floor(random()*3650))::int, -- Entre 3 meses y 10 años
    random() < 0.6,
    'MC' || (1000 + g)::text,
    true,
    (
        SELECT tr.id_tercero
        FROM "TerceroRol" tr
        WHERE tr.rol = 'Cliente'
        ORDER BY random()
        LIMIT 1
    ),
    now(),
    now()
FROM generate_series(0, 699) g
CROSS JOIN LATERAL (
    SELECT CASE WHEN random() < 0.6 THEN 'Perro' ELSE 'Gato' END AS especie
) e;


-- 5. 80 PRODUCTOS NUEVOS (codigo: P021 - P100)
INSERT INTO "Producto" (
    id_producto, codigo, nombre, precio_compra, precio_promedio_ponderado,
    precio_venta, porcentaje_iva, stock, activo, id_proveedor
)
SELECT
    gen_random_uuid(),
    'P' || LPAD((20 + g)::text, 3, '0'),
    (ARRAY['Vacuna','Desparasitante','Shampoo','Vitamina','Antibiótico','Alimento','Suplemento','Collar','Gotas','Jeringa',
           'Analgésico','Antihistamínico','Pomada','Spray Antipulgas','Arena Sanitaria','Snack','Probiótico','Calcetín Quirúrgico'])[1 + (floor(random()*18))::int]
    || ' ' ||
    (ARRAY['Canino','Felino','Universal','Premium','Plus','Medicado','Vet','Pro','Junior','Senior'])[1 + (floor(random()*10))::int]
    || ' #' || g,
    p.costo,
    p.costo,
    ROUND((p.costo * (1.35 + random()*0.45))::numeric, -2), -- Margen entre 35% y 80%
    19,
    (10 + floor(random()*150))::int,
    true,
    (
        SELECT tr.id_tercero
        FROM "TerceroRol" tr
        WHERE tr.rol = 'Proveedor'
        ORDER BY random()
        LIMIT 1
    )
FROM generate_series(1, 80) g
CROSS JOIN LATERAL (
    SELECT ROUND((5000 + random()*90000)::numeric, -2) AS costo
) p;