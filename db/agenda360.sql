CREATE TABLE negocio (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  tipo VARCHAR(40) NOT NULL,
  direccion VARCHAR(200), telefono VARCHAR(20), whatsapp VARCHAR(20),
  lat DECIMAL(10,7) NULL, lon DECIMAL(10,7) NULL,
  horario_apertura TIME, horario_cierre TIME,
  plan ENUM('basico','profesional','premium'),
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_negocio_tipo (tipo)
);
CREATE TABLE empleado (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, negocio_id BIGINT NOT NULL,
  nombre VARCHAR(120) NOT NULL, activo BOOLEAN DEFAULT TRUE,
  FOREIGN KEY (negocio_id) REFERENCES negocio(id)
);
CREATE TABLE servicio (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, negocio_id BIGINT NOT NULL,
  nombre VARCHAR(120) NOT NULL, precio_mxn DECIMAL(10,2) NOT NULL, duracion_min INT NOT NULL,
  FOREIGN KEY (negocio_id) REFERENCES negocio(id)
);
CREATE TABLE cliente (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(120) NOT NULL,
  whatsapp VARCHAR(20), correo VARCHAR(120) NULL,
  consentimiento_en TIMESTAMP NULL, aviso_version VARCHAR(20) NULL
);
CREATE TABLE cita (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, folio VARCHAR(20) UNIQUE NOT NULL,
  negocio_id BIGINT NOT NULL, cliente_id BIGINT NOT NULL, servicio_id BIGINT NOT NULL,
  empleado_id BIGINT NULL, fecha_hora DATETIME NOT NULL,
  estado ENUM('pendiente','confirmada','cancelada','reprogramada','completada') DEFAULT 'pendiente',
  cancelable_hasta DATETIME NULL,
  FOREIGN KEY (negocio_id) REFERENCES negocio(id),
  FOREIGN KEY (cliente_id) REFERENCES cliente(id),
  FOREIGN KEY (servicio_id) REFERENCES servicio(id),
  FOREIGN KEY (empleado_id) REFERENCES empleado(id),
  UNIQUE KEY uq_cita_slot (negocio_id, empleado_id, fecha_hora),
  INDEX idx_cita_fecha (negocio_id, fecha_hora)
);
CREATE TABLE recordatorio (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, cita_id BIGINT NOT NULL,
  canal ENUM('whatsapp','correo','ambos') NOT NULL,
  enviado_en TIMESTAMP NULL, estado ENUM('programado','enviado','fallido') DEFAULT 'programado',
  FOREIGN KEY (cita_id) REFERENCES cita(id)
);
CREATE TABLE suscripcion (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, negocio_id BIGINT NOT NULL,
  plan ENUM('basico','profesional','premium') NOT NULL, precio_mxn DECIMAL(10,2) NOT NULL,
  fecha_inicio DATE NOT NULL, fecha_fin DATE NULL,
  estado ENUM('activa','vencida','cancelada') DEFAULT 'activa',
  limite_empleados INT NULL, limite_citas_mes INT NULL,
  FOREIGN KEY (negocio_id) REFERENCES negocio(id)
);

INSERT INTO negocio (nombre, tipo, direccion, telefono, whatsapp, horario_apertura, horario_cierre, plan)
VALUES ('Barbería de ejemplo','barberia','Av. Ejemplo 123, Heroica Caborca','6370000000','6370000000','09:00:00','19:00:00','premium');
SET @negocio_id = LAST_INSERT_ID();
INSERT INTO empleado (negocio_id, nombre, activo) VALUES (@negocio_id,'Empleado ejemplo',TRUE);
SET @empleado_id = LAST_INSERT_ID();
INSERT INTO servicio (negocio_id, nombre, precio_mxn, duracion_min) VALUES (@negocio_id,'Corte de cabello',150.00,30);
SET @servicio_id = LAST_INSERT_ID();
INSERT INTO cliente (nombre, whatsapp, correo, consentimiento_en, aviso_version)
VALUES ('Cliente ejemplo','6371111111',NULL,NOW(),'2025-11');
SET @cliente_id = LAST_INSERT_ID();
INSERT INTO suscripcion (negocio_id, plan, precio_mxn, fecha_inicio, fecha_fin, estado, limite_empleados, limite_citas_mes)
VALUES (@negocio_id,'premium',399.00,'2026-11-23',NULL,'activa',3,NULL);
INSERT INTO cita (folio, negocio_id, cliente_id, servicio_id, empleado_id, fecha_hora, estado, cancelable_hasta)
VALUES ('A360-0001',@negocio_id,@cliente_id,@servicio_id,@empleado_id,'2026-12-09 10:00:00','confirmada','2026-12-07 10:00:00');
SET @cita_id = LAST_INSERT_ID();
INSERT INTO recordatorio (cita_id, canal, enviado_en, estado) VALUES (@cita_id,'whatsapp',NULL,'programado');

-- Prueba 1
SELECT c.folio, c.fecha_hora, c.estado, s.nombre AS servicio, cl.nombre AS cliente
FROM cita c JOIN servicio s ON s.id=c.servicio_id JOIN cliente cl ON cl.id=c.cliente_id
WHERE c.negocio_id=@negocio_id AND DATE(c.fecha_hora)='2026-12-09';
-- Prueba 3
SELECT nombre, whatsapp, consentimiento_en, aviso_version FROM cliente WHERE id=@cliente_id;

-- Prueba 2 (debe dar 1062): descomentar en la misma sesión
-- INSERT INTO cita (folio, negocio_id, cliente_id, servicio_id, empleado_id, fecha_hora, estado)
-- VALUES ('A360-0002',@negocio_id,@cliente_id,@servicio_id,@empleado_id,'2026-12-09 10:00:00','pendiente');
