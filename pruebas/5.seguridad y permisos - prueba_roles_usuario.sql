-- 5. Seguridad y permisos: pruebas de rol, bloqueo y REVOKE
-- NOTA: Ejecutar bloque por bloque (Ctrl + Enter), no todo el script a la vez.

-- 1. Listar roles creados
SELECT rolname, rolsuper, rolcanlogin
FROM pg_roles
WHERE rolname NOT LIKE 'pg_%'
ORDER BY rolname;

-- 2. Ver los permisos asignados al rol recepcionista
SELECT table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'recepcionista'
ORDER BY table_name, privilege_type;

-- 3. Cambiar a la sesión del rol recepcionista
SET ROLE recepcionista;
SELECT current_user;

-- 4. PERMISO CONCEDIDO (debe devolver registros)
SELECT * FROM "Mascota" LIMIT 5;

-- 5. PERMISO DENEGADO POR ROL (debe arrojar: permission denied for table HistoriaClinica)
SELECT * FROM "HistoriaClinica" LIMIT 5;

-- 6. Volver al usuario administrador
RESET ROLE;
SELECT current_user;

-- 7. Revocar el permiso de lectura sobre Mascota
REVOKE SELECT ON TABLE "Mascota" FROM recepcionista;

-- 8. Comprobar que el REVOKE surtió efecto (ahora debe arrojar: permission denied for table Mascota)
SET ROLE recepcionista;
SELECT * FROM "Mascota" LIMIT 5;

-- 9. Volver al usuario administrador
RESET ROLE;