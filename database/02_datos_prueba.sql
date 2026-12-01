-- =====================================================================
-- Datos de prueba ÚNICOS para todo el grupo (ficticios).
-- Todos los usuarios tienen la contraseña de prueba:  Eureka2026*
-- (hash BCrypt real, costo 12, generado con jbcrypt 0.4)
--
-- Si alguien necesita más datos, los agrega AL FINAL de este archivo en
-- su rama y lo avisa en el PR. No cambiar los IDs existentes: las pruebas
-- de los tres módulos dependen de ellos.
-- =====================================================================
USE eurekabank_db;

-- ---------------------------------------------------------------------
-- Clientes y titulares comerciales
-- ---------------------------------------------------------------------
INSERT INTO clientes (id_cliente, identificacion, nombre, apellido, correo, telefono) VALUES
(1, '1712345678',    'Juan',         'Pérez',          'juan.perez@example.com',      '0991234567'),
(2, '1799999999001', 'Supermercado', 'Los Andes',      'pagos@losandes.example',      '022345678'),
(3, '1723456789',    'María',        'López',          'maria.lopez@example.com',     '0987654321'),
(4, '0999999999',    'Administrador','EurekaBank',     'admin@eurekabank.example',    '022000000'),
(5, '1798888888001', 'Farmacia',     'El Sol',         'pagos@farmaciaelsol.example', '022111222');

-- ---------------------------------------------------------------------
-- Usuarios (contraseña de todos: Eureka2026*)
-- ---------------------------------------------------------------------
INSERT INTO usuarios (id_usuario, id_cliente, username, password_hash, rol, activo) VALUES
(1, 1, 'jperez', '$2a$12$tX.LpY5MK/0cMpmd8Tvxh.RIryzhY3lZJatPYZyt9Z1.4QxQxmE0y', 'CLIENTE', TRUE),
(2, 3, 'mlopez', '$2a$12$tX.LpY5MK/0cMpmd8Tvxh.RIryzhY3lZJatPYZyt9Z1.4QxQxmE0y', 'CLIENTE', TRUE),
(3, 4, 'admin',  '$2a$12$tX.LpY5MK/0cMpmd8Tvxh.RIryzhY3lZJatPYZyt9Z1.4QxQxmE0y', 'ADMIN',   TRUE);

-- ---------------------------------------------------------------------
-- Cuentas
--  1 Juan       AHORROS    2500.00 USD ACTIVA    -> CP01-CP07, pago QR
--  2 Los Andes  COMERCIAL  1000.00 USD ACTIVA    -> cuenta receptora QR
--  3 Juan       CORRIENTE     0.00 USD INACTIVA  -> CP08 (cuenta inactiva)
--  4 María      AHORROS     800.00 USD ACTIVA    -> QR08/QR16 (cuenta ajena)
--  5 Juan       AHORROS     300.00 EUR ACTIVA    -> QR12 (monedas diferentes), conversión EUR
--  6 Farmacia   COMERCIAL     0.00 USD ACTIVA    -> receptora del comercio INACTIVO
-- ---------------------------------------------------------------------
INSERT INTO cuentas (id_cuenta, id_cliente, numero_cuenta, tipo, saldo, moneda, estado) VALUES
(1, 1, '22000012345', 'AHORROS',   2500.00, 'USD', 'ACTIVA'),
(2, 2, '99000012345', 'COMERCIAL', 1000.00, 'USD', 'ACTIVA'),
(3, 1, '22000067890', 'CORRIENTE',    0.00, 'USD', 'INACTIVA'),
(4, 3, '22000054321', 'AHORROS',    800.00, 'USD', 'ACTIVA'),
(5, 1, '22000011111', 'AHORROS',    300.00, 'EUR', 'ACTIVA'),
(6, 5, '99000067890', 'COMERCIAL',    0.00, 'USD', 'ACTIVA');

-- Movimientos iniciales: el saldo de cada cuenta debe cuadrar con su historial.
INSERT INTO movimientos (id_cuenta, tipo, valor, descripcion, saldo_resultante) VALUES
(1, 'DEPOSITO', 2500.00, 'Depósito inicial de prueba', 2500.00),
(2, 'DEPOSITO', 1000.00, 'Depósito inicial de prueba', 1000.00),
(4, 'DEPOSITO',  800.00, 'Depósito inicial de prueba',  800.00),
(5, 'DEPOSITO',  300.00, 'Depósito inicial de prueba',  300.00);

-- ---------------------------------------------------------------------
-- PARTE 2: establecimientos y códigos QR
-- ---------------------------------------------------------------------
INSERT INTO establecimientos (id_establecimiento, nombre, ruc, direccion, telefono, correo, id_cuenta_receptora, estado) VALUES
(1, 'Supermercado Los Andes', '1799999999001', 'Av. Principal y Calle Central', '022345678', 'pagos@losandes.example',      2, 'ACTIVO'),
(2, 'Farmacia El Sol',        '1798888888001', 'Calle Secundaria 123',          '022111222', 'pagos@farmaciaelsol.example', 6, 'INACTIVO');

-- Contenido del QR = EUREKABANK|PAY|<token>
INSERT INTO codigos_qr (id_qr, id_establecimiento, token, estado, fecha_expiracion) VALUES
(1, 1, 'a3f15d8e-9a21-4e72-8d51-3c7f6b2a91d0', 'ACTIVO',   NULL),                   -- QR01 válido
(2, 1, '5b0c6f3e-2d4a-4c1b-9e8f-7a6b5c4d3e21', 'INACTIVO', NULL),                   -- QR03 inactivo
(3, 1, '9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b', 'ACTIVO',   '2025-01-01 00:00:00'),  -- QR04 expirado
(4, 2, 'c1d2e3f4-a5b6-4c7d-8e9f-0a1b2c3d4e5f', 'ACTIVO',   NULL);                   -- QR11 comercio inactivo

-- ---------------------------------------------------------------------
-- PARTE 3: agencias (coordenadas ilustrativas, no son sucursales reales)
-- AGE001-AGE003 vienen del enunciado; AGE004-AGE005 completan las 5 pedidas.
-- ---------------------------------------------------------------------
INSERT INTO agencias (codigo, nombre, direccion, ciudad, provincia, telefono, correo, latitud, longitud, horario, servicios, estado) VALUES
('AGE001', 'Agencia EurekaBank Centro',   'Centro de Quito',                  'Quito',      'Pichincha', '022345678', 'centro@eurekabank.example',   -0.2201640, -78.5123270, 'Lunes a viernes 09:00-17:00', 'Cajeros, depósitos, retiros, créditos', 'ACTIVA'),
('AGE002', 'Agencia EurekaBank Norte',    'Sector norte de Quito',            'Quito',      'Pichincha', '022345679', 'norte@eurekabank.example',    -0.1518200, -78.4841200, 'Lunes a viernes 09:00-17:00', 'Cajeros, depósitos, retiros, atención al cliente', 'ACTIVA'),
('AGE003', 'Agencia EurekaBank Valle',    'Sector del Valle de Los Chillos',  'Quito',      'Pichincha', '022345680', 'valle@eurekabank.example',    -0.2920000, -78.4590000, 'Lunes a viernes 09:00-17:00', 'Cajeros, depósitos, retiros, créditos', 'ACTIVA'),
('AGE004', 'Agencia EurekaBank Sur',      'Sector Quitumbe',                  'Quito',      'Pichincha', '022345681', 'sur@eurekabank.example',      -0.2967000, -78.5536000, 'Lunes a sábado 09:00-14:00',  'Cajeros, depósitos, retiros', 'ACTIVA'),
('AGE005', 'Agencia EurekaBank Sangolquí','Av. General Rumiñahui, Sangolquí', 'Sangolquí',  'Pichincha', '022345682', 'sangolqui@eurekabank.example', -0.3125000, -78.4453000, 'Lunes a viernes 09:00-17:00', 'Cajeros, depósitos, retiros, créditos', 'ACTIVA'),
('AGE006', 'Agencia EurekaBank Cumbayá',  'Sector Cumbayá (cerrada)',         'Quito',      'Pichincha', '022345683', 'cumbaya@eurekabank.example',  -0.2010000, -78.4310000, 'Cerrada',                     'Ninguno', 'INACTIVA');
