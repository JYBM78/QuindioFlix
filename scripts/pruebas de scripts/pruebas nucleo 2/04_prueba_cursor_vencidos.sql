SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DEL CURSOR: SP_REPORTE_VENCIDOS
PROMPT >> Este script tomara un usuario valido, lo pondra en mora de 60 dias (INACTIVO)
PROMPT >> y ejecutara el reporte donde el cursor lo deberia encontrar junto a los demas morosos.
PROMPT >> Ingrese el ID de un Usuario para atrasarlo forzadamente en su pago (Ej: 1):
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
    v_fecha_original DATE;
    v_estado_original VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    -- 1. Guardamos sus datos reales
    BEGIN
        SELECT fecha_ultimo_pago, estado_cuenta INTO v_fecha_original, v_estado_original
        FROM USUARIOS WHERE id_usuario = v_id_usuario;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Usuario no encontrado. Abortando simulacion.');
            RETURN;
    END;
    
    -- 2. Simulamos que no ha pagado desde hace 60 días
    UPDATE USUARIOS SET fecha_ultimo_pago = SYSDATE - 60, estado_cuenta = 'INACTIVO'
    WHERE id_usuario = v_id_usuario;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Paso 1: El usuario ' || v_id_usuario || ' fue modificado en la BD a INACTIVO con mora de 60 dias.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 2: EJECUTANDO EL CURSOR DE VENCIDOS...');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('');
    
    -- 3. Ejecutamos el procedimiento que contiene el cursor
    SP_REPORTE_VENCIDOS;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 3: RESTAURANDO USUARIO A SU NORMALIDAD...');
    
    -- 4. Restauramos sus datos reales
    UPDATE USUARIOS SET fecha_ultimo_pago = v_fecha_original, estado_cuenta = v_estado_original
    WHERE id_usuario = v_id_usuario;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Los datos volvieron a quedar exactos antes del test.');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA INTERACTIVA FINALIZADA CON EXITO.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ocurrio un error inesperado al modificar datos: ' || SQLERRM);
END;
/
SET VERIFY ON;
