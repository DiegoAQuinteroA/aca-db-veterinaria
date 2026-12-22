CREATE TYPE "tipo_persona" AS ENUM (
  'Natural',
  'Juridica'
);

CREATE TYPE "tipo_identificacion" AS ENUM (
  'CC',
  'NIT',
  'CE',
  'TI',
  'Pasaporte'
);

CREATE TYPE "nombre_rol" AS ENUM (
  'Cliente',
  'Veterinario',
  'Proveedor',
  'Usuario'
);

CREATE TYPE "estado_cita" AS ENUM (
  'Programada',
  'Atendida',
  'Cancelada'
);

CREATE TYPE "estado_pago" AS ENUM (
  'Pendiente',
  'Pagada',
  'Anulada'
);

CREATE TYPE "metodo_pago" AS ENUM (
  'Efectivo',
  'Tarjeta',
  'Transferencia',
  'Otro'
);

CREATE TYPE "tipo_control" AS ENUM (
  'Vacuna',
  'Desparasitacion',
  'Tratamiento',
  'Bano',
  'Otro'
);

CREATE TYPE "tipo_movimiento" AS ENUM (
  'Entrada_Compra',
  'Salida_Venta',
  'Salida_Control',
  'Ajuste_Inventario'
);

CREATE TABLE "Tercero" (
  "id_tercero" uuid PRIMARY KEY,
  "tipo_persona" tipo_persona NOT NULL DEFAULT 'Natural',
  "tipo_identificacion" tipo_identificacion NOT NULL DEFAULT 'CC',
  "identificacion" varchar(30) UNIQUE,
  "digito_verificacion" varchar(1),
  "nombre" varchar(120) NOT NULL,
  "apellido" varchar(120),
  "telefono" varchar(20),
  "correo" varchar(150),
  "direccion" varchar(200),
  "ciudad" varchar(80),
  "notas" text,
  "activo" boolean NOT NULL DEFAULT true,
  "creado_en" timestamp NOT NULL DEFAULT (now()),
  "actualizado_en" timestamp
);

CREATE TABLE "TerceroRol" (
  "id_tercero_rol" uuid PRIMARY KEY,
  "id_tercero" uuid NOT NULL,
  "rol" nombre_rol NOT NULL
);

CREATE TABLE "PerfilVeterinario" (
  "id_tercero" uuid PRIMARY KEY,
  "especialidad" varchar(100) NOT NULL,
  "registro_profesional" varchar(60)
);

CREATE TABLE "Mascota" (
  "id_mascota" uuid PRIMARY KEY,
  "nombre" varchar(100) NOT NULL,
  "especie" varchar(50) NOT NULL,
  "raza" varchar(80),
  "sexo" varchar(20),
  "fecha_nacimiento" date,
  "esterilizado" boolean DEFAULT false,
  "microchip" varchar(50) UNIQUE,
  "activo" boolean NOT NULL DEFAULT true,
  "id_cliente" uuid NOT NULL,
  "creado_en" timestamp NOT NULL DEFAULT (now()),
  "actualizado_en" timestamp
);

CREATE TABLE "Cita" (
  "id_cita" uuid PRIMARY KEY,
  "fecha" date NOT NULL,
  "hora" time NOT NULL,
  "estado" estado_cita NOT NULL DEFAULT 'Programada',
  "id_mascota" uuid NOT NULL,
  "id_veterinario" uuid NOT NULL,
  "creado_en" timestamp NOT NULL DEFAULT (now()),
  "actualizado_en" timestamp
);

CREATE TABLE "HistoriaClinica" (
  "id_historia" uuid PRIMARY KEY,
  "fecha" timestamp NOT NULL,
  "motivo" varchar(200) NOT NULL,
  "peso_kg" decimal(5,2),
  "temperatura_c" decimal(4,1),
  "frecuencia_cardiaca" integer,
  "frecuencia_respiratoria" integer,
  "diagnostico" text NOT NULL,
  "tratamiento" text,
  "observaciones" text,
  "id_mascota" uuid NOT NULL,
  "id_cita" uuid UNIQUE,
  "id_veterinario" uuid,
  "creado_en" timestamp NOT NULL DEFAULT (now()),
  "actualizado_en" timestamp
);

CREATE TABLE "Control" (
  "id_control" uuid PRIMARY KEY,
  "tipo" tipo_control NOT NULL,
  "fecha_aplicacion" date NOT NULL,
  "proxima_fecha" date,
  "observaciones" text,
  "id_mascota" uuid NOT NULL,
  "id_producto" uuid,
  "id_historia" uuid
);

CREATE TABLE "Producto" (
  "id_producto" uuid PRIMARY KEY,
  "codigo" varchar(40) UNIQUE,
  "nombre" varchar(120) NOT NULL,
  "precio_compra" decimal(10,2) NOT NULL,
  "precio_promedio_ponderado" decimal(10,2) NOT NULL,
  "precio_venta" decimal(10,2) NOT NULL,
  "porcentaje_iva" decimal(5,2) NOT NULL DEFAULT 0,
  "stock" integer NOT NULL DEFAULT 0,
  "activo" boolean NOT NULL DEFAULT true,
  "id_proveedor" uuid
);

CREATE TABLE "MovimientoInventario" (
  "id_movimiento" uuid PRIMARY KEY,
  "fecha" timestamp NOT NULL DEFAULT (now()),
  "tipo" tipo_movimiento NOT NULL,
  "cantidad" integer NOT NULL,
  "costo_unitario" decimal(10,2) NOT NULL,
  "observacion" varchar(200),
  "id_producto" uuid NOT NULL,
  "id_tercero_responsable" uuid
);

CREATE TABLE "Factura" (
  "id_factura" uuid PRIMARY KEY,
  "numero_referencia" varchar(50) UNIQUE NOT NULL,
  "fecha" timestamp NOT NULL,
  "metodo_pago" metodo_pago NOT NULL,
  "estado_pago" estado_pago NOT NULL DEFAULT 'Pagada',
  "subtotal" decimal(10,2) NOT NULL,
  "impuesto_total" decimal(10,2) NOT NULL DEFAULT 0,
  "descuento" decimal(10,2) NOT NULL DEFAULT 0,
  "total" decimal(10,2) NOT NULL,
  "id_cliente" uuid NOT NULL,
  "id_cajero" uuid,
  "creado_en" timestamp NOT NULL DEFAULT (now()),
  "actualizado_en" timestamp
);

CREATE TABLE "DetalleFactura" (
  "id_detalle" uuid PRIMARY KEY,
  "id_factura" uuid NOT NULL,
  "id_producto" uuid,
  "descripcion" varchar(200) NOT NULL,
  "cantidad" integer NOT NULL,
  "precio_unitario" decimal(10,2) NOT NULL,
  "costo_unitario_snapshot" decimal(10,2) NOT NULL,
  "impuesto_linea" decimal(10,2) NOT NULL DEFAULT 0,
  "descuento_linea" decimal(10,2) NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX ON "TerceroRol" ("id_tercero", "rol");

ALTER TABLE "TerceroRol" ADD FOREIGN KEY ("id_tercero") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "PerfilVeterinario" ADD FOREIGN KEY ("id_tercero") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Mascota" ADD FOREIGN KEY ("id_cliente") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Cita" ADD FOREIGN KEY ("id_mascota") REFERENCES "Mascota" ("id_mascota") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Cita" ADD FOREIGN KEY ("id_veterinario") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "HistoriaClinica" ADD FOREIGN KEY ("id_mascota") REFERENCES "Mascota" ("id_mascota") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "HistoriaClinica" ADD FOREIGN KEY ("id_cita") REFERENCES "Cita" ("id_cita") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "HistoriaClinica" ADD FOREIGN KEY ("id_veterinario") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Control" ADD FOREIGN KEY ("id_mascota") REFERENCES "Mascota" ("id_mascota") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Control" ADD FOREIGN KEY ("id_producto") REFERENCES "Producto" ("id_producto") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Control" ADD FOREIGN KEY ("id_historia") REFERENCES "HistoriaClinica" ("id_historia") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Producto" ADD FOREIGN KEY ("id_proveedor") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "MovimientoInventario" ADD FOREIGN KEY ("id_producto") REFERENCES "Producto" ("id_producto") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "MovimientoInventario" ADD FOREIGN KEY ("id_tercero_responsable") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Factura" ADD FOREIGN KEY ("id_cliente") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "Factura" ADD FOREIGN KEY ("id_cajero") REFERENCES "Tercero" ("id_tercero") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "DetalleFactura" ADD FOREIGN KEY ("id_factura") REFERENCES "Factura" ("id_factura") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "DetalleFactura" ADD FOREIGN KEY ("id_producto") REFERENCES "Producto" ("id_producto") DEFERRABLE INITIALLY IMMEDIATE;
