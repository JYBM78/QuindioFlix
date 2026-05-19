-- =======================================================================
-- NÚCLEO 3.3.2: ESCENARIO DE CONCURRENCIA DE DATOS
-- =======================================================================
-- Objetivo: Documentar y demostrar cómo Oracle maneja el bloqueo 
-- (Pessimistic Locking) de filas simultáneas provenientes de dos o más 
-- sesiones distintas, usando `SELECT ... FOR UPDATE`.
-- =======================================================================

-- =======================================================================
-- DESCRIPCIÓN DEL ESCENARIO DOCUMENTADO:
-- Dos administradores del sistema abren dos sesiones concurrentes en la 
-- base de datos, porque al mismo tiempo recibieron una solicitud para 
-- actualizar o modificar el plan de un mismo usuario (ej. ID = 1).
--
-- Si las dos transacciones hicieran un simple UPDATE de forma irresponsable, 
-- se podría perder uno de los cambios o crear una inconsistencia basada 
-- en una lectura vieja (Lost Update).
-- =======================================================================


/* 
============================================================
           INSTRUCCIONES DE EJECUCIÓN DEL ESCENARIO
============================================================
1. Abra su cliente (por ej. SQL Developer o SQL*Plus).
2. Cree una "Hoja de trabajo" para CONEXIÓN 1.
3. Cree una segunda "Hoja de trabajo" para CONEXIÓN 2 al mismo esquema.
4. Ejecute el Paso 1 (abajo) en la CONEXIÓN 1. Se bloqueará el registro por 15 segundos.
5. Inmediatamente ejecute el Paso 2 en la CONEXIÓN 2. Notará que se queda "cargando".
6. Una vez transcurran los resúmenes en la sesión 1, libere con el commit y observe
   cómo la sesión 2 automáticamente despierta, realiza el cambio y confirma.
============================================================
*/


-- ============================================================
-- PASO 1: EJECUTAR ESTO EN LA PRIMERA SESIÓN (CONEXIÓN 1)
-- ============================================================
/*
SET SERVEROUTPUT ON;
DECLARE
    v_usuario USUARIOS%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Solicitando bloqueo exclusivo sobre usuario 1...');
    
    -- El FOR UPDATE adquiere un LOCK (bloqueo) de fila exclusivo (Row Exclusive Lock).
    -- Otras sesiones podrán leer la fila (modo consistente con COMMIT), pero NO 
    -- podrán modificarla hasta que se libere este bloqueo.
    SELECT * 
    INTO v_usuario
    FROM USUARIOS 
    WHERE id_usuario = 1 
    FOR UPDATE;
    
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Bloqueo exitoso. Procesando lógica compleja de validación...');
    
    -- Simulación de retraso por sistema o verificación (espera 15 segundos)
    DBMS_SESSION.SLEEP(15); -- Nota: en versiones antiguas DBMS_LOCK.SLEEP(15);
    
    -- Efectuar actualización tras las validaciones y cálculos
    UPDATE USUARIOS 
    SET id_plan = 2 -- cambia a "Plan Premium"
    WHERE id_usuario = 1;
    
    -- COMMIT libera los seguros y consolida el cambio a Plan Premium.
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Actualización finalizada y confirmada. Bloqueo de fila liberado.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Ocurrió un error (Ej: timeout) y ejecutado rollback.');
END;
/
*/


-- ============================================================
-- PASO 2: EJECUTAR ESTO EN LA SEGUNDA SESIÓN (CONEXIÓN 2)
-- (Hacerlo antes de que transcurran los 15 segundos de la Sesión 1)
-- ============================================================
/*
SET SERVEROUTPUT ON;
BEGIN
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Solicitando actualizar el mismo registro (usuario 1)...');
    
    -- Debido a que la Sesión 1 ya bloqueó la fila al usar FOR UPDATE o 
    -- cualquier otro método implícito con DML, 
    -- esta instrucción UPDATE entrará en una "pila de espera" (Lock Wait).
    -- Este script pausará la ejecución en este punto exacto en la terminal.
    UPDATE USUARIOS 
    SET id_plan = 3 -- cambia a "Plan Estándar"
    WHERE id_usuario = 1;
    
    -- Esto sólo se procesará cuando la Sesión 1 efectúe el COMMIT o ROLLBACK.
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Actualización confirmada exitosamente tras ser liberado por la otra sesión.');
    
EXCEPTION
    -- Aquí podríamos en caso avanzado capturar ORA-00054 si en la sesión 1 usamos "FOR UPDATE NOWAIT"
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Fallo al intentar actualizar de forma concurrente.');
END;
/
*/


-- =======================================================================
-- REFLEXIÓN Y RESULTADO ESPERADO:
-- =======================================================================
-- Cuando la Sesión 2 ejecuta su UPDATE, el motor (Oracle) detecta el bloqueo 
-- adquirido por la Sesión 1.
-- El estado de la Sesión 2 pasa a "escribiendo bloqueo activo (blocking lock)".
-- Oracle previene de manera natural la condición de carrera sobre los datos garantizando
-- Consistencia y Aislamiento (Isolation property of ACID).
-- 
-- El valor definitivo (id_plan) en base de datos será 3, el indicado por el último 
-- COMMIT válido de la Sesión 2 al "sobrescribir" el registro en memoria de forma ordenada.
-- =======================================================================
