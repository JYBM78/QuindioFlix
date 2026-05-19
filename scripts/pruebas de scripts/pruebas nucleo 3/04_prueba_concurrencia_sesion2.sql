SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DE CONCURRENCIA: SESIÓN 2 (EN ESPERA/VÍCTIMA)
PROMPT >> Este script intentará actualizar el MISMO registro que la Sesión 1 tiene bloqueado.
PROMPT >> Ingrese el MISMO ID de Usuario de la Sesión 1 (Ej: 1):
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Solicitando modificar el registro (Id '||v_id_usuario||')...');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Intentando cambiar su Plan al número 3...');
    DBMS_OUTPUT.PUT_LINE('NOTA: Si el test funciona, la ejecución se pausará (Lock Wait) hasta que la Sesión 1 finalice.');
    
    -- Intento de actualización concurrente
    -- Esta instrucción es la que causará el Lock Wait orgánico.
    UPDATE USUARIOS SET id_plan = 3 WHERE id_usuario = v_id_usuario;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: ¡Actualización local confirmada exitosamente! (Plan cambiado a 3).');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 2: Esto sólo ocurrió tras ser liberado por el COMMIT de la Sesión 1.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('SESIÓN 2 ERROR: ACTUALIZACIÓN ABORTADA.');
        DBMS_OUTPUT.PUT_LINE('Detalle: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
END;
/
SET VERIFY ON;
