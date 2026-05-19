SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DE TRANSACCIÓN: RENOVACIÓN MENSUAL
PROMPT >> Este script verificará empíricamente que la renovación mensual procesa los registros
PROMPT >> utilizando SAVEPOINTS para aislar iteraciones fallidas en el cursor.

DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 1: Simulando disparo de renovación masiva a usuarios activos...');
    
    -- Iniciar la transacción
    SP_TR_RENOVACION_MENSUAL;
    
    DBMS_OUTPUT.PUT_LINE('Paso 2: Revisa la tabla PAGOS para verificar la generación automática masiva.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA INTERACTIVA COMPLETADA CON ÉXITO.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('ESTADO: OCURRIÓ UN ERROR CRÍTICO NO CONTROVERSIBLE EN LA RENOVACIÓN...');
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('Transacción total o parcial abortada dependiendo de controles en EXCEPTION.');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
END;
/

SET VERIFY ON;

-- =======================================================================
-- CONSULTAS DE VALIDACIÓN (Ejecútalas por separado después de correr el bloque)
-- =======================================================================
/*
-- 1. Verificar los nuevos pagos generados masivamente hoy por el sistema:
SELECT id_pago, id_usuario, monto, fecha, metodo_pago, estado_pago
FROM PAGOS 
WHERE metodo_pago = 'Sistema Automatizado' 
AND TRUNC(fecha) = TRUNC(SYSDATE);

-- 2. Verificar que los usuarios activos ahora tienen su fecha de último pago actualizada a hoy:
SELECT id_usuario, nombre, estado_cuenta, fecha_ultimo_pago 
FROM USUARIOS 
WHERE estado_cuenta = 'ACTIVO';
*/
