SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DE TRANSACCIÓN: ELIMINACIÓN DE CUENTA
PROMPT >> Este script eliminará TODA la información de un usuario dado.
PROMPT >> Use un usuario que no sea crítico para el modelo de pruebas (Ej: El usuario recién registrado en la otra prueba).
PROMPT >> Ingrese el ID del Usuario que desea eliminar por completo:
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario a procesar: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
    v_conteo NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 1: Verificando que el usuario ('||v_id_usuario||') exista...');
    
    SELECT COUNT(*) INTO v_conteo FROM USUARIOS WHERE id_usuario = v_id_usuario;
    
    IF v_conteo = 0 THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: El usuario ingresado no existe en la base de datos. Prueba abortada por el usuario.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Usuario ENCONTRADO. Procediendo con eliminación estricta jerárquica (Todo o Nada)...');
        
        -- Llamada a la transacción
        SP_TR_ELIMINAR_CUENTA(v_id_usuario);
        
        DBMS_OUTPUT.PUT_LINE('Paso 2: Transacción ejecutada sin errores que activen excepciones del sistema.');
        DBMS_OUTPUT.PUT_LINE('Paso 3: Validando integridad que se haya borrado al padre y por ende sus hijos...');
        
        SELECT COUNT(*) INTO v_conteo FROM USUARIOS WHERE id_usuario = v_id_usuario;
        IF v_conteo = 0 THEN
            DBMS_OUTPUT.PUT_LINE('ÉXITO: ESTADO CONFIRMADA. El usuario ' || v_id_usuario || ' ya no figura en la base de datos.');
        END IF;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('ESTADO: FALLÓ LA ELIMINACIÓN. TRANSACCIÓN ABORTADA Y REVERTIDA EN SU TOTALIDAD (ROLLBACK).');
        DBMS_OUTPUT.PUT_LINE('Error del motor interceptado: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
END;
/

SET VERIFY ON;
