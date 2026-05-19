REM 02_01_02: SP_CAMBIAR_PLAN (CON VALIDACION DE PERFILES)
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SP_CAMBIAR_PLAN(p_id_usuario NUMBER, p_id_nuevo_plan NUMBER) AS
    v_perfiles_actuales NUMBER;
    v_max_perfiles_nuevo NUMBER;
    v_nombre_nuevo_plan VARCHAR2(50);
    e_limite_perfiles EXCEPTION;
BEGIN
    -- Validar existencia y obtener limites
    SELECT nombre, max_perfiles INTO v_nombre_nuevo_plan, v_max_perfiles_nuevo 
    FROM PLANES WHERE id_plan = p_id_nuevo_plan;

    -- Contar perfiles actuales
    SELECT COUNT(*) INTO v_perfiles_actuales FROM PERFILES WHERE id_usuario = p_id_usuario;
    
    -- 3.2.4 b) Validar que no exceda el limite del nuevo plan
    IF v_perfiles_actuales > v_max_perfiles_nuevo THEN
        RAISE e_limite_perfiles;
    END IF;
    
    -- Actualizar plan
    UPDATE USUARIOS SET id_plan = p_id_nuevo_plan WHERE id_usuario = p_id_usuario;
    
    DBMS_OUTPUT.PUT_LINE('Cambio exitoso al plan ' || v_nombre_nuevo_plan || '.');
    COMMIT;

EXCEPTION
    WHEN e_limite_perfiles THEN
        RAISE_APPLICATION_ERROR(-20003, 'ERROR: No puede bajar de plan. El plan ' || v_nombre_nuevo_plan || 
                               ' solo permite ' || v_max_perfiles_nuevo || ' perfiles y usted tiene ' || v_perfiles_actuales);
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20007, 'ERROR: Usuario o Plan no encontrado.');
END;
/

PROMPT >> PRUEBA INTERACTIVA DE CAMBIO DE PLAN
PROMPT >> Ingrese el ID del usuario y el nuevo Plan (Ej: 1, 3)
EXEC SP_CAMBIAR_PLAN(&id_usuario, &id_nuevo_plan);

SET FEEDBACK ON;
