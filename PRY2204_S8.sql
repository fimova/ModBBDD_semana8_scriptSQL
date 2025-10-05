-- =================================================================
-- INSTRUCCIONES DE BORRADO PREVIO PARA ASEGURAR EJECUCIÓN LIMPIA
-- CON CASCADE CONSTRAINT PARA ELIMINAR RESTRICCIONES ASOCIADAS
-- Y BORRADO DE OBJETOS DE SECUENCIA
-- =================================================================

DROP TABLE region CASCADE CONSTRAINTS;
DROP TABLE afp CASCADE CONSTRAINTS;
DROP TABLE salud CASCADE CONSTRAINTS;
DROP TABLE medio_pago CASCADE CONSTRAINTS;
DROP TABLE categoria CASCADE CONSTRAINTS;
DROP TABLE marca CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE empleado CASCADE CONSTRAINTS;
DROP TABLE proveedor CASCADE CONSTRAINTS;
DROP TABLE producto CASCADE CONSTRAINTS;
DROP TABLE venta CASCADE CONSTRAINTS;
DROP TABLE detalle_venta CASCADE CONSTRAINTS;
DROP TABLE vendedor CASCADE CONSTRAINTS;
DROP TABLE administrativo CASCADE CONSTRAINTS;

DROP SEQUENCE seq_salud;
DROP SEQUENCE seq_empleado;

-- =================================================================
-- TABLAS BASE CREADAS A PARTIR DE MODELO MR NORMALIZADO DEL CASO 1:
-- =================================================================

CREATE TABLE region (
id_region NUMBER(4),
nom_region VARCHAR(255) NOT NULL
);

CREATE TABLE afp (
id_afp NUMBER(5)GENERATED ALWAYS AS IDENTITY START WITH 210 INCREMENT BY 6,
nom_afp VARCHAR (255) NOT NULL
);

CREATE TABLE salud (
id_salud NUMBER(4),
nom_salud VARCHAR(40) NOT NULL
);

CREATE TABLE medio_pago (
id_mpago NUMBER(3),
nombre_mpago VARCHAR(40) NOT NULL
);

CREATE TABLE categoria (
id_categoria NUMBER(3),
nombre_categoria VARCHAR(255) NOT NULL
);

CREATE TABLE marca (
id_marca NUMBER(3),
nombre_marca VARCHAR(25) NOT NULL
);

CREATE TABLE comuna (
id_comuna NUMBER(4),
nom_comuna VARCHAR(100) NOT NULL, 
cod_region NUMBER(4) NOT NULL
);

CREATE TABLE empleado (
id_empleado NUMBER(4),
rut_empleado VARCHAR(10) NOT NULL,
nombre_empleado VARCHAR(25) NOT NULL,
apellido_paterno VARCHAR(25) NOT NULL,
apellido_materno VARCHAR(25) NOT NULL,
fecha_contratacion DATE NOT NULL, 
sueldo_base NUMBER(10) NOT NULL,
bono_jefatura NUMBER(10),
activo CHAR(1) NOT NULL, 
tipo_empleado VARCHAR(25) NOT NULL,
cod_empleado NUMBER(4),
cod_salud NUMBER(4) NOT NULL,
cod_afp NUMBER(5) NOT NULL
);

CREATE TABLE proveedor (
id_proveedor NUMBER(5),
nombre_proveedor VARCHAR(150) NOT NULL,
rut_proveedor VARCHAR(10) NOT NULL,
telefono VARCHAR(10) NOT NULL,
email VARCHAR(200) NOT NULL,
direccion VARCHAR(200) NOT NULL,
cod_comuna NUMBER(4) NOT NULL
);

CREATE TABLE producto (
id_producto NUMBER(4),
nombre_producto VARCHAR(100) NOT NULL,
precio_unitario NUMBER NOT NULL, 
origen_nacional CHAR(1) NOT NULL,
stock_minimo NUMBER(3),
activo CHAR(1) NOT NULL,
cod_marca NUMBER(3) NOT NULL,
cod_categoria NUMBER(3) NOT NULL,
cod_proveedor NUMBER(5) NOT NULL
);

CREATE TABLE venta (
id_venta NUMBER(4) GENERATED ALWAYS AS IDENTITY START WITH 5050 INCREMENT BY 3,
fecha_venta DATE NOT NULL,
total_venta NUMBER(10) NOT NULL,
cod_mpago NUMBER(3) NOT NULL,
cod_empleado NUMBER(4) NOT NULL
);

CREATE TABLE detalle_venta (
cod_venta NUMBER(4),
cod_producto NUMBER(4),
cantidad NUMBER(6) NOT NULL
);

--subtipo de empleado
CREATE TABLE vendedor (
id_empleado NUMBER(4),
comision_venta NUMBER(5,2) NOT NULL
);

--subtipo de empleado
CREATE TABLE administrativo (
id_empleado NUMBER(4)
);

-- =====================================
-- CLAVES PRIMARIAS Y CLAVES FORANEAS:
-- =====================================

-- pk tabla region
ALTER TABLE region
ADD CONSTRAINT pk_region PRIMARY KEY (id_region);

-- pk tabla afp
ALTER TABLE afp
ADD CONSTRAINT pk_afp PRIMARY KEY (id_afp);

-- pk tabla salud
ALTER TABLE salud
ADD CONSTRAINT pk_salud PRIMARY KEY (id_salud);

-- pk tabla medio_pago
ALTER TABLE medio_pago
ADD CONSTRAINT pk_medio_pago PRIMARY KEY (id_mpago);

-- pk tabla categoria
ALTER TABLE categoria
ADD CONSTRAINT pk_categoria PRIMARY KEY (id_categoria);

-- pk tabla marca
ALTER TABLE marca
ADD CONSTRAINT pk_marca PRIMARY KEY (id_marca);

-- pk y fk tabla comuna
ALTER TABLE comuna
ADD CONSTRAINT pk_comuna PRIMARY KEY (id_comuna);

ALTER TABLE comuna
ADD CONSTRAINT fk_comuna_region FOREIGN KEY (cod_region) REFERENCES region (id_region);

-- pk y fk tabla empleado
ALTER TABLE empleado
ADD CONSTRAINT pk_empleado PRIMARY KEY (id_empleado);

ALTER TABLE empleado 
ADD CONSTRAINT fk_empleado_salud FOREIGN KEY (cod_salud) REFERENCES salud (id_salud);

ALTER TABLE empleado 
ADD CONSTRAINT fk_empleado_afp FOREIGN KEY (cod_afp) REFERENCES afp (id_afp);

ALTER TABLE empleado 
ADD CONSTRAINT fk_empleado_empleado FOREIGN KEY (cod_empleado) REFERENCES empleado (id_empleado);

-- pk y fk tabla proveeor
ALTER TABLE proveedor
ADD CONSTRAINT pk_proveedor PRIMARY KEY (id_proveedor);

ALTER TABLE proveedor
ADD CONSTRAINT fk_proveedor_comuna FOREIGN KEY (cod_comuna) REFERENCES comuna (id_comuna);

-- pk y fk tabla producto
ALTER TABLE producto
ADD CONSTRAINT pk_producto PRIMARY KEY (id_producto);

ALTER TABLE producto
ADD CONSTRAINT fk_producto_marca FOREIGN KEY (cod_marca) REFERENCES marca (id_marca);

ALTER TABLE producto
ADD CONSTRAINT fk_producto_categoria FOREIGN KEY (cod_categoria) REFERENCES categoria (id_categoria);

ALTER TABLE producto
ADD CONSTRAINT fk_producto_proveedor FOREIGN KEY (cod_proveedor) REFERENCES proveedor (id_proveedor);

-- pk y fk tabla venta
ALTER TABLE venta
ADD CONSTRAINT pk_venta PRIMARY KEY (id_venta);

ALTER TABLE venta
ADD CONSTRAINT fk_venta_empleado FOREIGN KEY (cod_empleado) REFERENCES empleado (id_empleado);

ALTER TABLE venta
ADD CONSTRAINT fk_venta_mpago FOREIGN KEY (cod_mpago) REFERENCES medio_pago (id_mpago);

-- pk y fk tabla detalle_venta
ALTER TABLE detalle_venta
ADD CONSTRAINT pk_detalle_venta PRIMARY KEY (cod_venta, cod_producto);

ALTER TABLE detalle_venta
ADD CONSTRAINT fk_det_venta_venta FOREIGN KEY (cod_venta) REFERENCES venta (id_venta);

ALTER TABLE detalle_venta
ADD CONSTRAINT fk_det_venta_producto FOREIGN KEY (cod_producto) REFERENCES producto (id_producto);

-- pk y fk tabla vendedor
ALTER TABLE vendedor
ADD CONSTRAINT pk_vendedor PRIMARY KEY (id_empleado);

ALTER TABLE vendedor
ADD CONSTRAINT fk_vendedor_empleado FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado);

-- pk y fk tabla administrativo
ALTER TABLE administrativo
ADD CONSTRAINT pk_administrativo PRIMARY KEY (id_empleado);

ALTER TABLE administrativo
ADD CONSTRAINT fk_administrativo_empleado FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado);

-- ==================================================================
-- ALTERACIÓN DE TABLAS SEGÚN REGLAS DE NEGOCIO ENTREGADAS EN CASO 2:
-- ==================================================================

ALTER TABLE empleado
ADD CONSTRAINT ck_sueldo_base CHECK (sueldo_base >= 400000);

ALTER TABLE vendedor
ADD CONSTRAINT ck_comision_venta CHECK (comision_venta BETWEEN 0 AND 0.25);

ALTER TABLE producto
ADD CONSTRAINT ck_stock_minimo CHECK (stock_minimo >= 3);

ALTER TABLE proveedor
ADD CONSTRAINT un_email UNIQUE (email);

ALTER TABLE marca
ADD CONSTRAINT un_nombre_marca UNIQUE (nombre_marca);

ALTER TABLE detalle_venta
ADD CONSTRAINT ck_cantidad CHECK (cantidad >= 1);

-- =============================================================
-- CREACIÓN DE SECUENCIAS Y POBLAMIENTO DEL MODELO SEGÚN CASO 3:
-- =============================================================

-- secuencia para poblar tabla salud
CREATE SEQUENCE seq_salud
START WITH 2050
INCREMENT BY 10;

-- secuencia para poblar tabla empleado
CREATE SEQUENCE seq_empleado
START WITH 750
INCREMENT BY 3;

-- ****************************
-- INSERT en tablas solicitadas
-- *****************************

-- población tabla region
INSERT INTO region (id_region, nom_region) VALUES (1, 'Región Metropolitana');
INSERT INTO region (id_region, nom_region) VALUES (2, 'Valparaíso');
INSERT INTO region (id_region, nom_region) VALUES (3, 'Biobío');
INSERT INTO region (id_region, nom_region) VALUES (4, 'Los Lagos');

-- población tabla empleado
INSERT INTO afp (nom_afp) VALUES ('AFP Habitat');
INSERT INTO afp (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO afp (nom_afp) VALUES ('AFP Provida');
INSERT INTO afp (nom_afp) VALUES ('AFP PlanVital');

-- poblacion tabla salud
INSERT INTO salud (id_salud, nom_salud)
VALUES (seq_salud.NEXTVAL, 'Fonasa');
INSERT INTO salud (id_salud, nom_salud)
VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');
INSERT INTO salud (id_salud, nom_salud)
VALUES (seq_salud.NEXTVAL, 'Isapre Banmédica');
INSERT INTO salud (id_salud, nom_salud)
VALUES (seq_salud.NEXTVAL, 'Isapre Cruz Blanca');

-- poblacion tabla medio pago
INSERT INTO medio_pago (id_mpago, nombre_mpago)
VALUES (11, 'Efectivo');
INSERT INTO medio_pago (id_mpago, nombre_mpago)
VALUES (12, 'Tarjeta Débito');
INSERT INTO medio_pago (id_mpago, nombre_mpago)
VALUES (13, 'Tarjeta Crédito');
INSERT INTO medio_pago (id_mpago, nombre_mpago)
VALUES (14, 'Cheque');

-- poblacion tabla empleado
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '11111111-1', 'Marcela', 'González', 'Pérez', TO_DATE('15-03-2022', 'DD-MM-YYYY'), 950000,
80000,'S', 'Administrativo', null, 2050, 210);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '22222222-2', 'José', 'Muñoz', 'Ramírez', TO_DATE('10-07-2021', 'DD-MM-YYYY'), 900000,
75000,'S', 'Administrativo', null, 2060, 216);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '33333333-3', 'Verónica', 'Soto', 'Alarcón', TO_DATE('05-01-2020', 'DD-MM-YYYY'), 880000,
70000,'S', 'Vendedor', 750, 2060, 228);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '44444444-4', 'Luis', 'Reyes', 'Fuentes', TO_DATE('01-04-2023', 'DD-MM-YYYY'), 560000,
null,'S', 'Vendedor', 750, 2070, 228);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '55555555-5', 'Claudia', 'Fernández', 'Lagos', TO_DATE('15-04-2023', 'DD-MM-YYYY'), 600000,
null,'S', 'Vendedor', 753, 2070, 216);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '66666666-6', 'Carlos', 'Navarro', 'Vega', TO_DATE('01-05-2023', 'DD-MM-YYYY'), 610000,
null,'S', 'Administrativo', 753, 2060, 210);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '77777777-7', 'Javiera', 'Pino', 'Rojas', TO_DATE('10-05-2023', 'DD-MM-YYYY'), 650000,
null,'S', 'Administrativo', 750, 2050, 210);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '88888888-8', 'Diego', 'Mella', 'Contreras', TO_DATE('12-05-2023', 'DD-MM-YYYY'), 620000,
null,'S', 'Vendedor', 750, 2060, 216);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '99999999-9', 'Fernanda', 'Salas', 'Herrera', TO_DATE('18-05-2023', 'DD-MM-YYYY'), 570000,
null,'S', 'Vendedor', 753, 2070, 228);
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno,
fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp)
VALUES (seq_empleado.NEXTVAL, '10101010-1', 'Tomás', 'Vidal', 'Espinoza', TO_DATE('01-06-2023', 'DD-MM-YYYY'), 530000,
null,'S', 'Vendedor', null, 2050, 222);

-- poblacion tabla vendedor
INSERT INTO vendedor (id_empleado, comision_venta) VALUES (759, 0.20);
INSERT INTO vendedor (id_empleado, comision_venta) VALUES (762, 0.10);
INSERT INTO vendedor (id_empleado, comision_venta) VALUES (771, 0.18);
INSERT INTO vendedor (id_empleado, comision_venta) VALUES (774, 0.12);
INSERT INTO vendedor (id_empleado, comision_venta) VALUES (777, 0.22);

-- poblacion tabla 
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (TO_DATE('12-02-2023', 'DD-MM-YYYY'), 225990, 12, 771);
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (TO_DATE('23-10-2023', 'DD-MM-YYYY'), 524990, 13, 777);
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (TO_DATE('17-02-2023', 'DD-MM-YYYY'), 466990, 11, 759);

-- ================================================
-- CREACIÓN DE INFORMES USANDO SELECT SEGÚN CASO 4:
-- ================================================

-- Informe 1:
SELECT
id_empleado AS "IDENTIFICADOR",
nombre_empleado ||' '|| apellido_paterno ||' '|| apellido_materno AS "NOMBRE COMPLETO",
sueldo_base AS "SALARIO",
bono_jefatura AS "BONIFICACION",
sueldo_base + bono_jefatura AS "SALARIO SIMULADO"
FROM empleado
WHERE activo = 'S' AND bono_jefatura IS NOT NULL
ORDER BY sueldo_base + bono_jefatura DESC, apellido_paterno DESC;

-- Informe 2:
SELECT 
nombre_empleado ||' '|| apellido_paterno ||' '|| apellido_materno AS "EMPLEADO",
sueldo_base AS "SUELDO",
sueldo_base * 0.08 AS "POSIBLE AUMENTO",
sueldo_base * 1.08 AS "SALARIO SIMULADO"
FROM empleado
WHERE sueldo_base BETWEEN 550000 AND 800000
ORDER BY sueldo_base ASC;