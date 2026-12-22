-- 5. Seguridad y permisos: creación de rol y asignación con GRANT

-- Crear el rol solo si aún no existe
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'recepcionista') THEN
        CREATE ROLE recepcionista
        LOGIN
        PASSWORD 'Recep2026';
    END IF;
END $$;

-- Dar permisos mínimos necesarios sobre citas
GRANT SELECT, INSERT
ON "Cita"
TO recepcionista;

-- Dar permiso de solo lectura sobre mascotas
GRANT SELECT
ON "Mascota"
TO recepcionista;