-- ============================================================================
-- Parking Lot ABC - Esquema MySQL 8 (InnoDB, utf8mb4)
-- Fuente: SRS-Parking_Lot-v2.0.md, seccion 6.1 "Modelo logico de datos".
-- Convenciones: snake_case, PK id_<entidad>, created_at/updated_at en todas
-- las tablas. Adiciones/ajustes respecto al SRS: ver CAMBIOS.md.
-- ============================================================================
CREATE DATABASE IF NOT EXISTS parking_lot
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parking_lot;

SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------------- 4.1 Roles
CREATE TABLE IF NOT EXISTS rol (
  id_rol      INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(40)  NOT NULL,
  descripcion VARCHAR(150) NULL,
  es_base     BOOLEAN      NOT NULL DEFAULT FALSE,
  estado      ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_rol_nombre UNIQUE (nombre),
  CONSTRAINT ck_rol_nombre CHECK (CHAR_LENGTH(nombre) BETWEEN 3 AND 40)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS permiso (
  id_permiso  INT AUTO_INCREMENT PRIMARY KEY,
  modulo      VARCHAR(40)  NOT NULL,
  accion      ENUM('ver','crear','editar','cambiar_estado','anular','exportar') NOT NULL,
  codigo      VARCHAR(60)  NOT NULL,
  descripcion VARCHAR(150) NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_permiso_codigo UNIQUE (codigo)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rol_permiso (
  id_rol     INT NOT NULL,
  id_permiso INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_rol, id_permiso),
  CONSTRAINT fk_rolperm_rol     FOREIGN KEY (id_rol)     REFERENCES rol (id_rol),
  CONSTRAINT fk_rolperm_permiso FOREIGN KEY (id_permiso) REFERENCES permiso (id_permiso)
) ENGINE=InnoDB;

-- ------------------------------------------------------------- 4.2 Usuarios
CREATE TABLE IF NOT EXISTS usuario (
  id_usuario               INT AUTO_INCREMENT PRIMARY KEY,
  tipo_documento           ENUM('CC','CE','TI','PAS','NIT') NOT NULL,
  numero_documento         VARCHAR(20)  NOT NULL,
  nombre_completo          VARCHAR(100) NOT NULL,
  correo                   VARCHAR(120) NOT NULL,
  celular                  VARCHAR(10)  NOT NULL,
  foto_url                 VARCHAR(255) NULL,
  id_rol                   INT          NOT NULL,
  contrasena_hash          VARCHAR(255) NOT NULL,
  estado                   ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  acepta_tratamiento_datos BOOLEAN      NOT NULL,
  fecha_autorizacion       DATETIME     NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_usuario_documento UNIQUE (tipo_documento, numero_documento),
  CONSTRAINT uq_usuario_correo    UNIQUE (correo),
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol),
  CONSTRAINT ck_usuario_datos CHECK (acepta_tratamiento_datos = TRUE)
) ENGINE=InnoDB;

-- --------------------------------------------------------------- 4.3 Acceso
CREATE TABLE IF NOT EXISTS token_recuperacion (
  id_token   INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT          NOT NULL,
  token_hash VARCHAR(255) NOT NULL,
  expira_en  DATETIME     NOT NULL,
  usado      BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_token_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS intento_acceso (
  id_intento       INT AUTO_INCREMENT PRIMARY KEY,
  numero_documento VARCHAR(20) NOT NULL,
  exitoso          BOOLEAN     NOT NULL,
  ip               VARCHAR(45) NULL,
  fecha            DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_intento_doc_fecha (numero_documento, fecha)
) ENGINE=InnoDB;

-- ------------------------------------------------- 4.4 Parqueaderos y celdas
CREATE TABLE IF NOT EXISTS parqueadero (
  id_parqueadero INT AUTO_INCREMENT PRIMARY KEY,
  nombre    VARCHAR(60)  NOT NULL,
  direccion VARCHAR(120) NOT NULL,
  pisos     TINYINT      NOT NULL DEFAULT 1,
  horario   VARCHAR(60)  NOT NULL DEFAULT '24 horas',
  estado    ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_parqueadero_nombre UNIQUE (nombre),
  CONSTRAINT ck_parqueadero_pisos CHECK (pisos BETWEEN 1 AND 20)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS puerta_acceso (
  id_puerta      INT AUTO_INCREMENT PRIMARY KEY,
  id_parqueadero INT NOT NULL,
  nombre VARCHAR(40) NOT NULL,
  tipo   ENUM('entrada','salida','mixta') NOT NULL,
  estado ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_puerta_nombre UNIQUE (id_parqueadero, nombre),
  CONSTRAINT fk_puerta_parqueadero FOREIGN KEY (id_parqueadero) REFERENCES parqueadero (id_parqueadero)
) ENGINE=InnoDB;

-- -------------------------------------------------------------- 4.5 Vehiculos
CREATE TABLE IF NOT EXISTS vehiculo (
  id_vehiculo    INT AUTO_INCREMENT PRIMARY KEY,
  placa          VARCHAR(7)  NOT NULL,
  tipo           ENUM('carro','moto') NOT NULL,
  color          VARCHAR(30) NOT NULL,
  marca          VARCHAR(40) NOT NULL,
  modelo         SMALLINT    NOT NULL,
  id_propietario INT         NULL,
  estado         ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_vehiculo_placa UNIQUE (placa),
  CONSTRAINT fk_vehiculo_propietario FOREIGN KEY (id_propietario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS celda (
  id_celda           INT AUTO_INCREMENT PRIMARY KEY,
  id_parqueadero     INT         NOT NULL,
  codigo             VARCHAR(10) NOT NULL,
  tipo_vehiculo      ENUM('carro','moto') NOT NULL,
  piso               TINYINT     NOT NULL,
  area               VARCHAR(20) NULL,
  estado             ENUM('disponible','ocupada','reservada','inhabilitada') NOT NULL DEFAULT 'disponible',
  id_vehiculo_actual INT         NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_celda_codigo UNIQUE (id_parqueadero, codigo),
  CONSTRAINT fk_celda_parqueadero FOREIGN KEY (id_parqueadero)     REFERENCES parqueadero (id_parqueadero),
  CONSTRAINT fk_celda_vehiculo    FOREIGN KEY (id_vehiculo_actual) REFERENCES vehiculo (id_vehiculo)
) ENGINE=InnoDB;

-- ------------------------------------------------------------ 4.6 Pico y placa
CREATE TABLE IF NOT EXISTS restriccion_placa (
  id_restriccion  INT AUTO_INCREMENT PRIMARY KEY,
  dia_semana      TINYINT      NOT NULL,
  tipo_vehiculo   ENUM('carro','moto') NOT NULL,
  digitos         VARCHAR(20)  NOT NULL,
  posicion_digito ENUM('ultimo','primero') NOT NULL DEFAULT 'ultimo',
  hora_inicio     TIME NOT NULL,
  hora_fin        TIME NOT NULL,
  vigente_desde   DATE NOT NULL,
  vigente_hasta   DATE NULL,
  estado          ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_restriccion_dia   CHECK (dia_semana BETWEEN 1 AND 7),
  CONSTRAINT ck_restriccion_horas CHECK (hora_fin > hora_inicio)
) ENGINE=InnoDB;

-- ------------------------------------------------------- 4.7 Ingreso y salida
CREATE TABLE IF NOT EXISTS movimiento (
  id_movimiento       INT AUTO_INCREMENT PRIMARY KEY,
  id_vehiculo         INT      NOT NULL,
  id_celda            INT      NOT NULL,
  id_puerta_entrada   INT      NOT NULL,
  fecha_hora_entrada  DATETIME NOT NULL,
  id_operador_entrada INT      NOT NULL,
  id_puerta_salida    INT      NULL,
  fecha_hora_salida   DATETIME NULL,
  minutos_estadia     INT      NULL,
  id_operador_salida  INT      NULL,
  estado              ENUM('abierto','cerrado','anulado') NOT NULL DEFAULT 'abierto',
  motivo_anulacion    VARCHAR(200) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_mov_vehiculo_estado (id_vehiculo, estado),
  INDEX idx_mov_entrada (fecha_hora_entrada),
  CONSTRAINT fk_mov_vehiculo  FOREIGN KEY (id_vehiculo)          REFERENCES vehiculo (id_vehiculo),
  CONSTRAINT fk_mov_celda     FOREIGN KEY (id_celda)             REFERENCES celda (id_celda),
  CONSTRAINT fk_mov_pentrada  FOREIGN KEY (id_puerta_entrada)    REFERENCES puerta_acceso (id_puerta),
  CONSTRAINT fk_mov_opentrada FOREIGN KEY (id_operador_entrada)  REFERENCES usuario (id_usuario),
  CONSTRAINT fk_mov_psalida   FOREIGN KEY (id_puerta_salida)     REFERENCES puerta_acceso (id_puerta),
  CONSTRAINT fk_mov_opsalida  FOREIGN KEY (id_operador_salida)   REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ticket (
  id_ticket     INT AUTO_INCREMENT PRIMARY KEY,
  id_movimiento INT         NOT NULL,
  codigo        VARCHAR(12) NOT NULL,
  fecha_emision DATETIME    NOT NULL,
  impreso       BOOLEAN     NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_ticket_movimiento UNIQUE (id_movimiento),
  CONSTRAINT uq_ticket_codigo     UNIQUE (codigo),
  CONSTRAINT fk_ticket_movimiento FOREIGN KEY (id_movimiento) REFERENCES movimiento (id_movimiento)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------- 4.8 Tarifas
CREATE TABLE IF NOT EXISTS tarifa (
  id_tarifa          INT AUTO_INCREMENT PRIMARY KEY,
  nombre             VARCHAR(60) NOT NULL,
  tipo_vehiculo      ENUM('carro','moto') NOT NULL,
  tipo_cliente       ENUM('ocasional','registrado') NOT NULL,
  valor_primera_hora DECIMAL(12,2) NOT NULL,
  minutos_fraccion   SMALLINT NOT NULL,
  valor_fraccion     DECIMAL(12,2) NOT NULL,
  tope_diario        DECIMAL(12,2) NULL,
  minutos_gracia     SMALLINT NOT NULL DEFAULT 0,
  vigente_desde      DATETIME NOT NULL,
  vigente_hasta      DATETIME NULL,
  estado             ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_tarifa_primera  CHECK (valor_primera_hora > 0),
  CONSTRAINT ck_tarifa_fraccion CHECK (minutos_fraccion BETWEEN 1 AND 60 AND valor_fraccion >= 0),
  CONSTRAINT ck_tarifa_tope     CHECK (tope_diario IS NULL OR tope_diario >= valor_primera_hora),
  CONSTRAINT ck_tarifa_gracia   CHECK (minutos_gracia BETWEEN 0 AND 30)
) ENGINE=InnoDB;

-- ------------------------------------------------------------- 4.11 Descuentos
CREATE TABLE IF NOT EXISTS descuento (
  id_descuento         INT AUTO_INCREMENT PRIMARY KEY,
  nombre               VARCHAR(60) NOT NULL,
  tipo                 ENUM('porcentaje','valor_fijo') NOT NULL,
  valor                DECIMAL(12,2) NOT NULL,
  aplica_tipo_cliente  ENUM('todos','ocasional','registrado') NOT NULL DEFAULT 'todos',
  aplica_tipo_vehiculo ENUM('todos','carro','moto') NOT NULL DEFAULT 'todos',
  minutos_minimos      INT NULL,
  vigente_desde        DATETIME NOT NULL,
  vigente_hasta        DATETIME NULL,
  estado               ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_descuento_nombre UNIQUE (nombre),
  CONSTRAINT ck_descuento_valor CHECK (valor > 0 AND (tipo <> 'porcentaje' OR valor <= 100))
) ENGINE=InnoDB;

-- ------------------------------------------------------------ 4.10 Membresias
CREATE TABLE IF NOT EXISTS plan_membresia (
  id_plan       INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(60) NOT NULL,
  tipo_vehiculo ENUM('carro','moto') NOT NULL,
  valor_mensual DECIMAL(12,2) NOT NULL,
  dias_vigencia SMALLINT NOT NULL DEFAULT 30,
  beneficios    VARCHAR(300) NULL,
  estado        ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_plan_nombre UNIQUE (nombre),
  CONSTRAINT ck_plan_valor CHECK (valor_mensual > 0)
) ENGINE=InnoDB;

-- membresia.id_factura se enlaza con ALTER TABLE mas abajo (referencia circular con factura)
CREATE TABLE IF NOT EXISTS membresia (
  id_membresia INT AUTO_INCREMENT PRIMARY KEY,
  id_plan      INT  NOT NULL,
  id_cliente   INT  NOT NULL,
  id_vehiculo  INT  NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin    DATE NOT NULL,
  estado       ENUM('activa','vencida','cancelada') NOT NULL DEFAULT 'activa',
  id_factura   INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_membresia_plan     FOREIGN KEY (id_plan)     REFERENCES plan_membresia (id_plan),
  CONSTRAINT fk_membresia_cliente  FOREIGN KEY (id_cliente)  REFERENCES usuario (id_usuario),
  CONSTRAINT fk_membresia_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculo (id_vehiculo)
) ENGINE=InnoDB;

-- ------------------------------------------------------- 4.9 Facturacion y pagos
CREATE TABLE IF NOT EXISTS liquidacion (
  id_liquidacion         INT AUTO_INCREMENT PRIMARY KEY,
  id_movimiento          INT NOT NULL,
  id_tarifa              INT NULL,
  minutos_cobrados       INT NOT NULL DEFAULT 0,
  valor_bruto            DECIMAL(12,2) NOT NULL DEFAULT 0,
  id_descuento           INT NULL,
  valor_descuento        DECIMAL(12,2) NOT NULL DEFAULT 0,
  cubierto_por_membresia BOOLEAN NOT NULL DEFAULT FALSE,
  valor_total            DECIMAL(12,2) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_liquidacion_movimiento UNIQUE (id_movimiento),
  CONSTRAINT ck_liquidacion_total CHECK (valor_total >= 0),
  CONSTRAINT fk_liq_movimiento FOREIGN KEY (id_movimiento) REFERENCES movimiento (id_movimiento),
  CONSTRAINT fk_liq_tarifa     FOREIGN KEY (id_tarifa)     REFERENCES tarifa (id_tarifa),
  CONSTRAINT fk_liq_descuento  FOREIGN KEY (id_descuento)  REFERENCES descuento (id_descuento)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS factura (
  id_factura       INT AUTO_INCREMENT PRIMARY KEY,
  numero           VARCHAR(20) NOT NULL,
  id_liquidacion   INT NULL,
  id_membresia     INT NULL,
  id_cliente       INT NULL,
  total            DECIMAL(12,2) NOT NULL,
  fecha_emision    DATETIME NOT NULL,
  estado           ENUM('emitida','anulada') NOT NULL DEFAULT 'emitida',
  motivo_anulacion VARCHAR(200) NULL,
  cufe             VARCHAR(100) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_factura_numero UNIQUE (numero),
  CONSTRAINT fk_factura_liquidacion FOREIGN KEY (id_liquidacion) REFERENCES liquidacion (id_liquidacion),
  CONSTRAINT fk_factura_membresia   FOREIGN KEY (id_membresia)   REFERENCES membresia (id_membresia),
  CONSTRAINT fk_factura_cliente     FOREIGN KEY (id_cliente)     REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

ALTER TABLE membresia
  ADD CONSTRAINT fk_membresia_factura FOREIGN KEY (id_factura) REFERENCES factura (id_factura);

CREATE TABLE IF NOT EXISTS pago (
  id_pago        INT AUTO_INCREMENT PRIMARY KEY,
  id_factura     INT NOT NULL,
  metodo         ENUM('efectivo','tarjeta','transferencia','qr') NOT NULL,
  valor          DECIMAL(12,2) NOT NULL,
  valor_recibido DECIMAL(12,2) NULL,
  cambio         DECIMAL(12,2) NULL,
  referencia     VARCHAR(40) NULL,
  id_operador    INT NOT NULL,
  fecha          DATETIME NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_pago_valor CHECK (valor > 0),
  CONSTRAINT fk_pago_factura  FOREIGN KEY (id_factura)  REFERENCES factura (id_factura),
  CONSTRAINT fk_pago_operador FOREIGN KEY (id_operador) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cierre_caja (
  id_cierre                INT AUTO_INCREMENT PRIMARY KEY,
  id_operador              INT NOT NULL,
  inicio_turno             DATETIME NOT NULL,
  fin_turno                DATETIME NOT NULL,
  total_sistema_por_metodo JSON NOT NULL,
  efectivo_contado         DECIMAL(12,2) NOT NULL,
  diferencia               DECIMAL(12,2) NOT NULL,
  observaciones            VARCHAR(200) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_cierre_operador FOREIGN KEY (id_operador) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

-- -------------------------------------------------------------- 4.12 Reservas
CREATE TABLE IF NOT EXISTS reserva (
  id_reserva        INT AUTO_INCREMENT PRIMARY KEY,
  codigo            VARCHAR(12) NOT NULL,
  id_cliente        INT NOT NULL,
  id_vehiculo       INT NOT NULL,
  id_celda          INT NOT NULL,
  fecha_hora_inicio DATETIME NOT NULL,
  minutos_espera    SMALLINT NOT NULL DEFAULT 30,
  estado            ENUM('confirmada','cumplida','cancelada','vencida') NOT NULL DEFAULT 'confirmada',
  id_movimiento     INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_reserva_codigo UNIQUE (codigo),
  CONSTRAINT fk_reserva_cliente    FOREIGN KEY (id_cliente)    REFERENCES usuario (id_usuario),
  CONSTRAINT fk_reserva_vehiculo   FOREIGN KEY (id_vehiculo)   REFERENCES vehiculo (id_vehiculo),
  CONSTRAINT fk_reserva_celda      FOREIGN KEY (id_celda)      REFERENCES celda (id_celda),
  CONSTRAINT fk_reserva_movimiento FOREIGN KEY (id_movimiento) REFERENCES movimiento (id_movimiento)
) ENGINE=InnoDB;

-- ----------------------------------------------------------- 4.13 Incidencias
CREATE TABLE IF NOT EXISTS incidencia (
  id_incidencia     INT AUTO_INCREMENT PRIMARY KEY,
  codigo            VARCHAR(12) NOT NULL,
  tipo              ENUM('rayon','choque','atropellamiento','golpe_muro') NOT NULL,
  id_vehiculo       INT NOT NULL,
  id_celda          INT NULL,
  fecha_hora_evento DATETIME NOT NULL,
  descripcion       VARCHAR(500) NOT NULL,
  evidencia_url     VARCHAR(255) NULL,
  id_operador       INT NOT NULL,
  estado            ENUM('abierta','en_seguimiento','cerrada') NOT NULL DEFAULT 'abierta',
  solucion          VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_incidencia_codigo UNIQUE (codigo),
  CONSTRAINT fk_inc_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculo (id_vehiculo),
  CONSTRAINT fk_inc_celda    FOREIGN KEY (id_celda)    REFERENCES celda (id_celda),
  CONSTRAINT fk_inc_operador FOREIGN KEY (id_operador) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS seguimiento_incidencia (
  id_seguimiento INT AUTO_INCREMENT PRIMARY KEY,
  id_incidencia  INT NOT NULL,
  nota           VARCHAR(500) NOT NULL,
  id_usuario     INT NOT NULL,
  fecha          DATETIME NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_seg_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencia (id_incidencia),
  CONSTRAINT fk_seg_usuario    FOREIGN KEY (id_usuario)    REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

-- ------------------------------------------------ 4.14 Monitoreo, placas y alertas
CREATE TABLE IF NOT EXISTS lectura_placa (
  id_lectura    INT AUTO_INCREMENT PRIMARY KEY,
  placa_leida   VARCHAR(10) NOT NULL,
  confianza     DECIMAL(5,2) NOT NULL,
  id_puerta     INT NOT NULL,
  fecha_hora    DATETIME NOT NULL,
  imagen_url    VARCHAR(255) NULL,
  estado        ENUM('pendiente','confirmada','descartada') NOT NULL DEFAULT 'pendiente',
  id_movimiento INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_lectura_confianza CHECK (confianza BETWEEN 0 AND 100),
  CONSTRAINT fk_lectura_puerta     FOREIGN KEY (id_puerta)     REFERENCES puerta_acceso (id_puerta),
  CONSTRAINT fk_lectura_movimiento FOREIGN KEY (id_movimiento) REFERENCES movimiento (id_movimiento)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS alerta (
  id_alerta  INT AUTO_INCREMENT PRIMARY KEY,
  tipo       ENUM('pico_y_placa','ocupacion_alta','incidencia','permanencia_larga','sin_tarifa','lectura_dudosa') NOT NULL,
  mensaje    VARCHAR(200) NOT NULL,
  referencia VARCHAR(40) NULL,
  fecha      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  leida      BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notificacion (
  id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT NOT NULL,
  tipo       ENUM('reserva','membresia','factura','incidencia','datos') NOT NULL,
  titulo     VARCHAR(80)  NOT NULL,
  mensaje    VARCHAR(300) NOT NULL,
  canal      ENUM('app','correo','ambos') NOT NULL DEFAULT 'app',
  enviada    BOOLEAN NOT NULL DEFAULT FALSE,
  leida      BOOLEAN NOT NULL DEFAULT FALSE,
  fecha      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_notif_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

-- ------------------------------------------------- Bitacora (RNF-SEG-07) [ADICION]
CREATE TABLE IF NOT EXISTS bitacora (
  id_bitacora    INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario     INT NULL,
  accion         VARCHAR(60) NOT NULL,
  entidad        VARCHAR(40) NOT NULL,
  id_registro    INT NULL,
  valor_anterior JSON NULL,
  valor_nuevo    JSON NULL,
  fecha          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_bitacora_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;
