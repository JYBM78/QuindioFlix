SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DEL TRIGGER: TRG_LIMIT_PERFILES
PROMPT >> Este script analizara el limite de plan de un usuario e intentara crear un perfil nuevo.
PROMPT >> Ingrese el ID del Usuario que desea usar para la prueba (Ej: 2, que tiene plan Estandar):
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
    v_plan_nombre VARCHAR2(50);
    v_max_perfiles NUMBER;
    v_actuales NUMBER;
    v_nuevo_id_perfil NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    -- Obtener informacion del plan actual del usuario
    BEGIN
        SELECT pl.nombre, pl.max_perfiles INTO v_plan_nombre, v_max_perfiles 
        FROM PLANES pl JOIN USUARIOS u ON pl.id_plan = u.id_plan
        WHERE u.id_usuario = v_id_usuario;
        
        -- Obtener conteo de perfiles actuales
        SELECT COUNT(*) INTO v_actuales FROM PERFILES WHERE id_usuario = v_id_usuario;
        
        DBMS_OUTPUT.PUT_LINE('Paso 1: Analisis del Usuario ' || v_id_usuario);
        DBMS_OUTPUT.PUT_LINE('- Plan contratado: ' || v_plan_nombre);
        DBMS_OUTPUT.PUT_LINE('- Limite maximo de perfiles: ' || v_max_perfiles);
        DBMS_OUTPUT.PUT_LINE('- Perfiles creados actualmente: ' || v_actuales);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('ERROR: El usuario ' || v_id_usuario || ' no existe.');
            RETURN;
    END;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 2: Intentando insertar un nuevo perfil extra...');
    
    -- Intentar insertar un nuevo perfil
    BEGIN
        -- Generar ID unico usando la secuencia
        SELECT SEQ_PERFILES.NEXTVAL INTO v_nuevo_id_perfil FROM DUAL;
        
        INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
        VALUES (v_nuevo_id_perfil, v_id_usuario, 'Perfil de Prueba ' || v_nuevo_id_perfil, 'avatar_test.png', 'ADULTO');
        
        -- Si llega aqui, es porque no salio error (aun tenia cupo en su plan)
        DBMS_OUTPUT.PUT_LINE('EXITO: El perfil ' || v_nuevo_id_perfil || ' fue creado correctamente.');
        DBMS_OUTPUT.PUT_LINE('El trigger PERMITIO la operacion porque el limite ("' || v_max_perfiles || '") aun no ha sido superado.');
        
        -- Guardamos el cambio en la base de datos
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('(Se aplico COMMIT exitosamente para guardar el perfil en la BD).');
        
    EXCEPTION
        WHEN OTHERS THEN
            -- Si llega aqui, el trigger lo bloqueo
            DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
            DBMS_OUTPUT.PUT_LINE('Paso 3: INSERCION BLOQUEADA EXITOSAMENTE POR EL TRIGGER');
            DBMS_OUTPUT.PUT_LINE('Mensaje de error arrojado por Oracle:');
            DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA INTERACTIVA FINALIZADA.');
END;
/

SET VERIFY ON;
