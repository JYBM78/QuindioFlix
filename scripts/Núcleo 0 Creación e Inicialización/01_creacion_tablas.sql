-- SCRIPT DE CREACIÓN DE TABLAS - QUINDIOFLIX
-- BASE DE DATOS II - PROYECTO FINAL - VERSION UNIFICADA

-- 1. LIMPIEZA PREVIA (RESET DEL ESQUEMA)
BEGIN
    FOR t IN (SELECT table_name FROM user_tables) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
    FOR s IN (SELECT sequence_name FROM user_sequences) LOOP
        EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

-- 2. SEQUENCIAS PARA LLAVES PRIMARIAS
CREATE SEQUENCE SEQ_USUARIOS START WITH 100 INCREMENT BY 1;
CREATE SEQUENCE SEQ_PERFILES START WITH 100 INCREMENT BY 1;
CREATE SEQUENCE SEQ_PAGOS START WITH 100 INCREMENT BY 1;
CREATE SEQUENCE SEQ_REPRODUCCIONES START WITH 500 INCREMENT BY 1;
CREATE SEQUENCE SEQ_REPORTES START WITH 100 INCREMENT BY 1;

-- 3. TABLA PLANES
CREATE TABLE PLANES (
    id_plan NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL,
    precio_mensual NUMBER(10,2) NOT NULL,
    num_pantallas NUMBER(2) NOT NULL,
    calidad_video VARCHAR2(20) NOT NULL,
    max_perfiles NUMBER(2) NOT NULL,
    CONSTRAINT chk_plan_nombre CHECK (nombre IN ('Básico', 'Estándar', 'Premium'))
);
COMMENT ON TABLE PLANES IS 'Almacena la definición de los planes de suscripción';

-- 4. TABLA USUARIOS
CREATE TABLE USUARIOS (
    id_usuario NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    telefono VARCHAR2(20),
    fecha_nacimiento DATE NOT NULL,
    ciudad_residencia VARCHAR2(50) NOT NULL,
    id_plan NUMBER NOT NULL,
    estado_cuenta VARCHAR2(20) DEFAULT 'ACTIVO',
    fecha_ultimo_pago DATE,
    CONSTRAINT fk_usu_plan FOREIGN KEY (id_plan) REFERENCES PLANES(id_plan),
    CONSTRAINT chk_usu_estado CHECK (estado_cuenta IN ('ACTIVO', 'INACTIVO'))
);
COMMENT ON TABLE USUARIOS IS 'Maestro de suscriptores del servicio';

-- 5. TABLA PERFILES
CREATE TABLE PERFILES (
    id_perfil NUMBER PRIMARY KEY,
    id_usuario NUMBER NOT NULL,
    nombre VARCHAR2(50) NOT NULL,
    avatar VARCHAR2(200),
    tipo VARCHAR2(20) NOT NULL,
    CONSTRAINT fk_per_usu FOREIGN KEY (id_usuario) REFERENCES USUARIOS(id_usuario),
    CONSTRAINT chk_per_tipo CHECK (tipo IN ('ADULTO', 'INFANTIL'))
);

-- 6. TABLA DEPARTAMENTOS
CREATE TABLE DEPARTAMENTOS (
    id_depto NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL,
    id_jefe NUMBER -- Se añadirá el FK después de crear EMPLEADOS
);

-- 7. TABLA EMPLEADOS (MODERADORES / ADMINS)
CREATE TABLE EMPLEADOS (
    id_empleado NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    id_depto NUMBER NOT NULL,
    id_supervisor NUMBER,
    rol VARCHAR2(50),
    CONSTRAINT fk_emp_depto FOREIGN KEY (id_depto) REFERENCES DEPARTAMENTOS(id_depto),
    CONSTRAINT fk_emp_sup FOREIGN KEY (id_supervisor) REFERENCES EMPLEADOS(id_empleado)
);

-- FK Circular para el Jefe de Departamento
ALTER TABLE DEPARTAMENTOS ADD CONSTRAINT fk_dep_jefe FOREIGN KEY (id_jefe) REFERENCES EMPLEADOS(id_empleado);

-- 8. TABLA CATEGORIAS
CREATE TABLE CATEGORIAS (
    id_categoria NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL
);

-- 9. TABLA GENEROS
CREATE TABLE GENEROS (
    id_genero NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL
);

-- 10. TABLA CONTENIDO
CREATE TABLE CONTENIDO (
    id_contenido NUMBER PRIMARY KEY,
    titulo VARCHAR2(150) NOT NULL,
    anio_lanzamiento NUMBER(4),
    duracion VARCHAR2(50),
    sinopsis CLOB,
    clasificacion_edad VARCHAR2(5) NOT NULL,
    fecha_agregado DATE DEFAULT SYSDATE,
    es_original CHAR(1) DEFAULT 'N',
    popularidad NUMBER DEFAULT 0,
    id_categoria NUMBER NOT NULL,
    id_empleado_resp NUMBER,
    CONSTRAINT fk_con_cat FOREIGN KEY (id_categoria) REFERENCES CATEGORIAS(id_categoria),
    CONSTRAINT fk_con_emp FOREIGN KEY (id_empleado_resp) REFERENCES EMPLEADOS(id_empleado),
    CONSTRAINT chk_con_edad CHECK (clasificacion_edad IN ('TP', '+7', '+13', '+16', '+18')),
    CONSTRAINT chk_con_ori CHECK (es_original IN ('Y', 'N'))
);

-- 11. TABLA CONTENIDO_GENERO
CREATE TABLE CONTENIDO_GENERO (
    id_contenido NUMBER,
    id_genero NUMBER,
    PRIMARY KEY (id_contenido, id_genero),
    CONSTRAINT fk_cg_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT fk_cg_gen FOREIGN KEY (id_genero) REFERENCES GENEROS(id_genero)
);

-- 12. TABLA TEMPORADAS
CREATE TABLE TEMPORADAS (
    id_temporada NUMBER PRIMARY KEY,
    id_contenido NUMBER NOT NULL,
    numero_temporada NUMBER(2) NOT NULL,
    CONSTRAINT fk_tem_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido)
);

-- 13. TABLA EPISODIOS
CREATE TABLE EPISODIOS (
    id_episodio NUMBER PRIMARY KEY,
    id_temporada NUMBER NOT NULL,
    titulo VARCHAR2(150) NOT NULL,
    duracion NUMBER,
    numero_episodio NUMBER(3) NOT NULL,
    CONSTRAINT fk_epi_tem FOREIGN KEY (id_temporada) REFERENCES TEMPORADAS(id_temporada)
);

-- 14. TABLA REPRODUCCIONES
CREATE TABLE REPRODUCCIONES (
    id_reproduccion NUMBER PRIMARY KEY,
    id_perfil NUMBER NOT NULL,
    id_contenido NUMBER NOT NULL,
    id_episodio NUMBER,
    fecha_hora_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_hora_fin TIMESTAMP,
    dispositivo VARCHAR2(50),
    porcentaje_avance NUMBER(3) DEFAULT 0,
    CONSTRAINT fk_rep_per FOREIGN KEY (id_perfil) REFERENCES PERFILES(id_perfil),
    CONSTRAINT fk_rep_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT fk_rep_epi FOREIGN KEY (id_episodio) REFERENCES EPISODIOS(id_episodio),
    CONSTRAINT chk_rep_porc CHECK (porcentaje_avance BETWEEN 0 AND 100)
);

-- 15. TABLA CALIFICACIONES
CREATE TABLE CALIFICACIONES (
    id_perfil NUMBER,
    id_contenido NUMBER,
    estrellas NUMBER(1) NOT NULL,
    resenia VARCHAR2(500),
    PRIMARY KEY (id_perfil, id_contenido),
    CONSTRAINT fk_cal_per FOREIGN KEY (id_perfil) REFERENCES PERFILES(id_perfil),
    CONSTRAINT fk_cal_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT chk_cal_est CHECK (estrellas BETWEEN 1 AND 5)
);

-- 16. TABLA FAVORITOS
CREATE TABLE FAVORITOS (
    id_perfil NUMBER,
    id_contenido NUMBER,
    PRIMARY KEY (id_perfil, id_contenido),
    CONSTRAINT fk_fav_per FOREIGN KEY (id_perfil) REFERENCES PERFILES(id_perfil),
    CONSTRAINT fk_fav_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido)
);

-- 17. TABLA PAGOS
CREATE TABLE PAGOS (
    id_pago NUMBER PRIMARY KEY,
    id_usuario NUMBER NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    monto NUMBER(10,2) NOT NULL,
    metodo_pago VARCHAR2(50),
    estado_pago VARCHAR2(20) NOT NULL,
    CONSTRAINT fk_pag_usu FOREIGN KEY (id_usuario) REFERENCES USUARIOS(id_usuario),
    CONSTRAINT chk_pag_est CHECK (estado_pago IN ('EXITOSO', 'FALLIDO', 'PENDIENTE', 'REEMBOLSADO'))
);

-- 18. TABLA REPORTES
CREATE TABLE REPORTES (
    id_reporte NUMBER PRIMARY KEY,
    id_perfil_reporta NUMBER NOT NULL,
    id_contenido NUMBER NOT NULL,
    id_moderador NUMBER,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    descripcion VARCHAR2(500),
    estado VARCHAR2(20) DEFAULT 'PENDIENTE',
    CONSTRAINT fk_repo_per FOREIGN KEY (id_perfil_reporta) REFERENCES PERFILES(id_perfil),
    CONSTRAINT fk_repo_con FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT fk_repo_mod FOREIGN KEY (id_moderador) REFERENCES EMPLEADOS(id_empleado),
    CONSTRAINT chk_repo_est CHECK (estado IN ('PENDIENTE', 'RESUELTO'))
);

-- 19. TABLA RELACION_CONTENIDO
CREATE TABLE RELACION_CONTENIDO (
    id_contenido_1 NUMBER,
    id_contenido_2 NUMBER,
    tipo_relacion VARCHAR2(50) NOT NULL,
    PRIMARY KEY (id_contenido_1, id_contenido_2),
    CONSTRAINT fk_rc_con1 FOREIGN KEY (id_contenido_1) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT fk_rc_con2 FOREIGN KEY (id_contenido_2) REFERENCES CONTENIDO(id_contenido)
);

-- 20. TABLA REFERIDOS (NUEVA - SISTEMA DE FIDELIZACION)
CREATE TABLE REFERIDOS (
    id_usuario_referidor NUMBER NOT NULL,
    id_usuario_referido NUMBER NOT NULL,
    fecha_referencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    beneficio_aplicado CHAR(1) DEFAULT 'N',
    PRIMARY KEY (id_usuario_referidor, id_usuario_referido),
    CONSTRAINT fk_ref_rdor FOREIGN KEY (id_usuario_referidor) REFERENCES USUARIOS(id_usuario),
    CONSTRAINT fk_ref_rdido FOREIGN KEY (id_usuario_referido) REFERENCES USUARIOS(id_usuario),
    CONSTRAINT chk_ref_ben CHECK (beneficio_aplicado IN ('Y', 'N'))
);

PROMPT >> ESTRUCTURA DE 20 TABLAS CREADA CORRECTAMENTE (INCLUYENDO REFERIDOS).
