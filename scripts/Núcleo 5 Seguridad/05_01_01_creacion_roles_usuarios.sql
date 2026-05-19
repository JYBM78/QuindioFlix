-- =======================================================================
-- NÚCLEO 5: ADMINISTRACIÓN DE ACCESO A LA BD (SEGURIDAD) - QUINDIOFLIX
-- =======================================================================
-- RESULTADO DE APRENDIZAJE: R.A.1 Administrar componentes fundamentales
-- Requisito Previo: Ingresa como el usuario SYSTEM o SYS (DBA) para ejecutar este script.
-- =======================================================================

-- -----------------------------------------------------------------------
-- d) CREACIÓN DE PERFIL LIMITADOR DE RECURSOS (PROFILE)
-- -----------------------------------------------------------------------
-- Activamos la restricción general en la instancia (Si ya está activado o la BD es PDB, usar FORCE si es necesario o ignorar)
ALTER SYSTEM SET RESOURCE_LIMIT = TRUE SCOPE=BOTH;

-- Crear un PROFILE estandarizado que protege el sistema y audita fallos
CREATE PROFILE PROF_QUINDIOFLIX LIMIT
    SESSIONS_PER_USER 2            -- Máximo 2 sesiones concurrentes (evita saturación en BD)
    IDLE_TIME 15                   -- Desconecta (mata) la sesión del usuario tras 15 minutos inactivo
    FAILED_LOGIN_ATTEMPTS 3        -- Bloquea la cuenta al 3er intento fallido de clave (Anti Fuerza Bruta)
    PASSWORD_LOCK_TIME 1;          -- Bloquea la cuenta permanentemente por 1 día (o hasta que admin desbloquee)

-- -----------------------------------------------------------------------
-- a) , b) y e) ESQUEMA DE ROLES Y GARANTÍA DE PRIVILEGIOS
-- -----------------------------------------------------------------------

-- (Bloque Opcional CleanUp: Limpiar roles y usuarios en caso de repetición)
BEGIN
    FOR rec IN (SELECT role FROM dba_roles WHERE role IN ('ROL_ADMIN', 'ROL_ANALISTA', 'ROL_SOPORTE', 'ROL_CONTENIDO')) LOOP
        EXECUTE IMMEDIATE 'DROP ROLE ' || rec.role;
    END LOOP;
    FOR rec IN (SELECT username FROM dba_users WHERE username IN ('USER_ADMIN', 'USER_ANALISTA', 'USER_SOPORTE', 'USER_CONTENIDO')) LOOP
        EXECUTE IMMEDIATE 'DROP USER ' || rec.username || ' CASCADE';
    END LOOP;
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- >>>> 1. ROL_ADMIN (Administrador Completo)
CREATE ROLE ROL_ADMIN;
GRANT CREATE SESSION TO ROL_ADMIN;
GRANT CREATE USER, ALTER USER, DROP USER TO ROL_ADMIN;
GRANT SELECT ANY TABLE, INSERT ANY TABLE, UPDATE ANY TABLE, DELETE ANY TABLE TO ROL_ADMIN;
GRANT EXECUTE ANY PROCEDURE TO ROL_ADMIN;

-- >>>> 2. ROL_ANALISTA (Visualización y Analítica Gerencial)
CREATE ROLE ROL_ANALISTA;
GRANT CREATE SESSION TO ROL_ANALISTA;
GRANT SELECT ANY TABLE TO ROL_ANALISTA; -- SELECT indiscriminado a todas las métricas y vistas.
GRANT EXECUTE ANY PROCEDURE TO ROL_ANALISTA; -- Permitir correr los reportes de consumo.

-- >>>> 3. ROL_SOPORTE (Auxiliar de Cliente)
CREATE ROLE ROL_SOPORTE;
GRANT CREATE SESSION TO ROL_SOPORTE;
GRANT SELECT ON USUARIOS TO ROL_SOPORTE;
GRANT SELECT ON PERFILES TO ROL_SOPORTE;
GRANT SELECT ON PAGOS TO ROL_SOPORTE;
GRANT SELECT ON PLANES TO ROL_SOPORTE; -- El MER usa PLANES en lugar de SUSCRIPCIONES
GRANT INSERT, UPDATE ON PAGOS TO ROL_SOPORTE;

-- Procedimiento auxiliar "Soporte Cambio Plan" (Supliendo el requisito)
CREATE OR REPLACE PROCEDURE SP_CAMBIAR_PLAN(p_id_usuario NUMBER, p_id_nuevo_plan NUMBER) AS
BEGIN
    UPDATE USUARIOS SET id_plan = p_id_nuevo_plan WHERE id_usuario = p_id_usuario;
    COMMIT;
END;
/
-- Brindar el privilegio estricto de ejecución SÓLO sobre este SP al equipo de soporte.
GRANT EXECUTE ON SP_CAMBIAR_PLAN TO ROL_SOPORTE;


-- >>>> 4. ROL_CONTENIDO (Gestor del Catálogo y la Plataforma Multimedia)
CREATE ROLE ROL_CONTENIDO;
GRANT CREATE SESSION TO ROL_CONTENIDO;
GRANT SELECT, INSERT, UPDATE, DELETE ON CONTENIDO TO ROL_CONTENIDO;
GRANT SELECT, INSERT, UPDATE, DELETE ON TEMPORADAS TO ROL_CONTENIDO;
GRANT SELECT, INSERT, UPDATE, DELETE ON EPISODIOS TO ROL_CONTENIDO;
GRANT SELECT, INSERT, UPDATE, DELETE ON GENEROS TO ROL_CONTENIDO;
GRANT SELECT ON REPRODUCCIONES TO ROL_CONTENIDO;
GRANT SELECT ON CALIFICACIONES TO ROL_CONTENIDO;

-- -----------------------------------------------------------------------
-- CREACIÓN DE USUARIOS BASE (ASIGNANDO SUS ROLES Y LÍMITES)
-- -----------------------------------------------------------------------

-- Usuario Administrador (Lleva el Profile Creado)
CREATE USER USER_ADMIN IDENTIFIED BY QuindioAdmin123 PROFILE PROF_QUINDIOFLIX;
GRANT ROL_ADMIN TO USER_ADMIN;

-- Usuario Analista
CREATE USER USER_ANALISTA IDENTIFIED BY QuindioAnalis123 PROFILE PROF_QUINDIOFLIX;
GRANT ROL_ANALISTA TO USER_ANALISTA;

-- Usuario Soporte
CREATE USER USER_SOPORTE IDENTIFIED BY QuindioSopor123 PROFILE PROF_QUINDIOFLIX;
GRANT ROL_SOPORTE TO USER_SOPORTE;

-- Usuario Gestor de Contenido
CREATE USER USER_CONTENIDO IDENTIFIED BY QuindioCont123 PROFILE PROF_QUINDIOFLIX;
GRANT ROL_CONTENIDO TO USER_CONTENIDO;

PROMPT >> SEGURIDAD OK: 4 ROLES Y 4 USUARIOS HAN SIDO CREADOS CON DELIMITACIONES EXACTAS Y PROFILE ASIGNADO.
