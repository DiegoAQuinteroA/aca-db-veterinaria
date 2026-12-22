# Base de Datos – Clínica Veterinaria (PostgreSQL + Docker)

Infraestructura de base de datos relacional para la gestión integral de una clínica veterinaria, desplegada en **PostgreSQL 16.16** sobre **Docker** con inicialización automática de esquema y datos de prueba, control de acceso por roles, scripts de auditoría/optimización y respaldo automatizado en Windows.

## Características principales

* **Entorno reproducible en 1 paso:** Contenedor Docker preconfigurado que crea automáticamente el modelo relacional (11 tablas, 8 tipos `ENUM` y 18 llaves foráneas) y carga un conjunto realista de datos masivos (500+ clientes, 700 mascotas, 1,000 citas, historias clínicas, controles, 1,000 movimientos de inventario y 600 facturas).
* **Automatización de mantenimiento y backups:** Script en PowerShell integrado con el Programador de Tareas de Windows que ejecuta `VACUUM ANALYZE`, respaldos lógicos validados (`pg_dump` + `pg_restore --list`), reportes de estado, logs detallados y rotación automática a 7 días.
* **Administración y auditoría SQL:** Colección de scripts listos para consultar almacenamiento/tablespaces, gestionar seguridad basada en roles (`GRANT`/`REVOKE`), ejecutar pruebas de recuperación ante fallas y medir rendimiento con índices (`EXPLAIN ANALYZE`).

---

## Tecnologías y herramientas

| Herramienta | Uso |
| :--- | :--- |
| **PostgreSQL 16.16** | Motor de base de datos relacional. |
| **Docker & Docker Compose** | Contenerización, persistencia de volúmenes e inicialización automática. |
| **Windows PowerShell** | Instalador automático y script de respaldo/mantenimiento. |
| **Programador de Tareas (Windows)** | Ejecución diaria desatendida a las 8:00 PM. |
| **DBeaver** | Cliente SQL recomendado para administración y ejecución de consultas. |
| **Git & GitHub** | Control de versiones y distribución del entorno. |

---

## Estructura del repositorio

```text
aca-db-veterinaria/
├── docker-compose.yml                              # Configuración del contenedor PostgreSQL 16.16 y volúmenes
├── instalar.ps1                                    # Prepara carpetas locales, levanta Docker y registra la tarea programada
├── instalar.bat                                    # Lanzador de 1 clic (evita restricciones de ExecutionPolicy)
├── README.md                                       # Documentación del proyecto
├── scripts/
│   └── respaldo_veterinaria.ps1                    # Rutina de mantenimiento, respaldo, verificación, reportes y logs
├── sql/                                            # Se ejecuta AUTOMÁTICAMENTE al inicializar el contenedor
│   ├── 01_MER.sql                                  # Esquema completo: tipos ENUM, tablas, índices y llaves foráneas
│   ├── 02_llenadoDB_parte1.sql                     # Carga inicial: terceros, roles, veterinarios, mascotas y productos
│   └── 03_llenadoDB_parte2.sql                     # Carga transaccional: citas, historias, controles, inventario y facturas
└── pruebas/                                        # Scripts de ejecución MANUAL en DBeaver
    ├── 3.recursos db-tablaspaces-tamaños-pesos.sql
    ├── 5.seguridad y permisos - Seguridad_roles_usuario.sql
    ├── 5.seguridad y permisos - prueba_roles_usuario.sql
    ├── 6.respaldo y recuperacion.sql
    └── 7.Optimización y monitoreo.sql
```

> **Nota:** La carpeta `sql/` contiene exclusivamente los scripts de inicialización automática. Los archivos dentro de `pruebas/` deben ejecutarse manualmente según necesidad.

---

## Instalación y puesta en marcha

### Requisitos previos
* **Docker Desktop** instalado y en ejecución.
* **Windows** con PowerShell.
* **DBeaver** (o cualquier cliente compatible con PostgreSQL).

### 1. Clonar el repositorio
```powershell
git clone https://github.com/DiegoAQuinteroA/aca-db-veterinaria.git
cd aca-db-veterinaria
```

### 2. Ejecutar el instalador
Ubica el archivo **`instalar.bat`** en la raíz del proyecto, haz clic derecho sobre él y selecciona **Ejecutar como administrador**.

El proceso realizará automáticamente:
1. Creación de la carpeta `Documentos\aca-db-respaldoVeterinaria` con los directorios `Respaldos`, `Scripts`, `Reportes` y `Logs`.
2. Copia de `respaldo_veterinaria.ps1` en `Documentos\aca-db-respaldoVeterinaria\Scripts\`.
3. Despliegue del contenedor `aca-db-veterinaria` mediante `docker compose up -d`, creando las tablas y poblando la base de datos.
4. Registro de la tarea programada **`Respaldo_DB_Veterinaria_Docker`** en Windows para ejecutarse todos los días a las **8:00 PM** (con ejecución diferida si el equipo estuvo apagado).

### 3. Conectar desde DBeaver
Configura una nueva conexión de tipo **PostgreSQL** con los siguientes parámetros:

| Parámetro | Valor |
| :--- | :--- |
| **Host** | `localhost` |
| **Puerto** | `5432` |
| **Base de datos** | `veterinaria` |
| **Usuario** | `admindb` |
| **Contraseña** | `AdminDB21#` |

### 4. Verificar la automatización
Para lanzar una ejecución manual inmediata y revisar el resultado en el log:
```powershell
# Ejecutar la tarea programada manualmente
Start-ScheduledTask -TaskName "Respaldo_DB_Veterinaria_Docker"

# Consultar las últimas líneas del log
$base = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "aca-db-respaldoVeterinaria"
Get-Content "$base\Logs\mantenimiento.log" -Tail 15
```
Tras unos segundos verás un nuevo archivo `veterinaria_YYYY-MM-DD_HH-mm-ss.backup` en `Respaldos\` y un informe `.txt` en `Reportes\`.

---

## Administración y operación

### Almacenamiento y recursos
El script `pruebas/3.recursos db-tablaspaces-tamaños-pesos.sql` permite inspeccionar:
* Tablespaces activos y sus ubicaciones (`pg_tablespace`).
* Tamaño total en disco de la base de datos `veterinaria` (`pg_database_size`).
* Peso ocupado por cada tabla ordenado de mayor a menor (`pg_total_relation_size`).

### Mantenimiento y respaldos automáticos
En cada ejecución, `scripts/respaldo_veterinaria.ps1` realiza el siguiente flujo:
1. Verifica que Docker y el contenedor `aca-db-veterinaria` estén activos.
2. Ejecuta mantenimiento preventivo con `VACUUM ANALYZE;`.
3. Genera un respaldo lógico en formato binario personalizado (`pg_dump -Fc`).
4. Valida la integridad del respaldo antes de copiarlo (`pg_restore --list`).
5. Transfiere el archivo `.backup` a `Respaldos\` y limpia el archivo temporal dentro del contenedor.
6. Genera un reporte de estado (tamaño de BD, sesiones activas y *Cache Hit Ratio*) en `Reportes\`.
7. Elimina respaldos con más de **7 días** de antigüedad y registra toda la actividad en `Logs\mantenimiento.log`.

### Seguridad y control de acceso
Los scripts de seguridad implementan el principio de mínimo privilegio:
* `pruebas/5.seguridad y permisos - Seguridad_roles_usuario.sql`: crea el rol `recepcionista` con acceso de inicio de sesión (`LOGIN`) y otorga permisos puntuales (`SELECT`, `INSERT` sobre `"Cita"` y `SELECT` sobre `"Mascota"`).
* `pruebas/5.seguridad y permisos - prueba_roles_usuario.sql`: audita roles y privilegios activos, valida el acceso permitido y el bloqueo sobre información restringida (`"HistoriaClinica"`), y demuestra la revocación de permisos con `REVOKE`.

### Recuperación ante fallas
Para probar una restauración completa tras una pérdida accidental (por ejemplo, ejecutando la simulación de borrado de `"Cita"` en `pruebas/6.respaldo y recuperacion.sql`):

```powershell
# Localizar el respaldo más reciente
$base = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "aca-db-respaldoVeterinaria"
$ultimoBackup = Get-ChildItem "$base\Respaldos\veterinaria_*.backup" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

# Copiar al contenedor, restaurar y limpiar el temporal
docker cp $ultimoBackup.FullName "aca-db-veterinaria:/tmp/recuperar.backup"
docker exec -u postgres aca-db-veterinaria pg_restore -U admindb -d veterinaria --clean --if-exists /tmp/recuperar.backup
docker exec -u root aca-db-veterinaria rm -f /tmp/recuperar.backup
```

Luego verifica en DBeaver con `SELECT count(*) FROM "Cita";` que los registros fueron restaurados.

### Optimización y monitoreo
El archivo `pruebas/7.Optimización y monitoreo.sql` compara planes de ejecución mediante `EXPLAIN ANALYZE` antes y después de crear el índice compuesto `idx_cita_fecha_estado ON "Cita" (fecha, estado)`, además de listar los índices activos en el esquema `public`.

---

## Solución de problemas frecuentes

* **La base de datos arrancó vacía (sin tablas ni datos):** PostgreSQL solo ejecuta los archivos de `sql/` cuando el volumen es nuevo. Reinicia el entorno desde cero:
  ```powershell
  docker compose down -v
  docker compose up -d
  ```
* **Puerto `5432` ocupado:** Si ya existe una instancia local de PostgreSQL en el equipo, detén ese servicio o cambia el mapeo en `docker-compose.yml` a `"5433:5432"` y actualiza el puerto en DBeaver.
* **No se registró la tarea programada:** Ejecuta `instalar.bat` usando **clic derecho → Ejecutar como administrador**.