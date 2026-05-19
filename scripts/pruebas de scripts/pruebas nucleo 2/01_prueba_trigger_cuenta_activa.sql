SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DEL TRIGGER: TRG_REP_CUENTA_ACTIVA
PROMPT >> Este script inactivara un usuario temporalmente, intentara reproducir contenido y luego lo restaurara.
PROMPT >> Ingrese el ID del Usuario que desea usar para la prueba (Ej: 1):
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario: '

PROMPT >> Ingrese el ID de uno de los perfiles de ese usuario (Ej: 1):
ACCEPT v_id_perf NUMBER PROMPT 'ID Perfil: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
    v_id_perfil NUMBER := &v_id_perf;
    v_estado_anterior VARCHAR2(20);
BEGIN
    -- Guardar estado actual
    SELECT estado_cuenta INTO v_estado_anterior FROM USUARIOS WHERE id_usuario = v_id_usuario;
    
    -- Inactivar cuenta temporalmente
    UPDATE USUARIOS SET estado_cuenta = 'INACTIVO' WHERE id_usuario = v_id_usuario;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 1: Usuario ' || v_id_usuario || ' inactivado exitosamente.');
    
    -- Intentar insertar reproduccion
    BEGIN
        -- Usamos SEQ_REPRODUCCIONES.NEXTVAL para que no haya conflicto de llaves primarias
        INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, dispositivo, porcentaje_avance)
        VALUES (SEQ_REPRODUCCIONES.NEXTVAL, v_id_perfil, 1, 'TV', 0);
        
        DBMS_OUTPUT.PUT_LINE('ERROR: El trigger fallo. Dejo insertar la reproduccion.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
            DBMS_OUTPUT.PUT_LINE('Paso 2: INTENTO DE REPRODUCCION BLOQUEADO POR EL TRIGGER');
            DBMS_OUTPUT.PUT_LINE('Mensaje de error arrojado: ' || SQLERRM);
    END;

    -- Restaurar cuenta a su estado original
    UPDATE USUARIOS SET estado_cuenta = v_estado_anterior WHERE id_usuario = v_id_usuario;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 3: Usuario ' || v_id_usuario || ' restaurado a su estado original ('|| v_estado_anterior ||').');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA INTERACTIVA FINALIZADA CON EXITO.');
END;
/

SET VERIFY ON;
