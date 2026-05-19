REM 02_03_02: TRG_LIMIT_PERFILES (VALIDACION POR PLAN)
CREATE OR REPLACE TRIGGER TRG_LIMIT_PERFILES
BEFORE INSERT ON PERFILES
FOR EACH ROW
DECLARE
    v_actuales NUMBER;
    v_max NUMBER;
    v_plan_nombre VARCHAR2(50);
BEGIN
    -- Obtener perfiles actuales del usuario
    SELECT COUNT(*) INTO v_actuales FROM PERFILES WHERE id_usuario = :NEW.id_usuario;
    
    -- Obtener limites segun plan (Basico: 2, Estandar: 3, Premium: 5)
    SELECT pl.nombre, pl.max_perfiles INTO v_plan_nombre, v_max 
    FROM PLANES pl JOIN USUARIOS u ON pl.id_plan = u.id_plan
    WHERE u.id_usuario = :NEW.id_usuario;
    
    -- 3.2.5 b) Validar limite
    IF v_actuales >= v_max THEN
        RAISE_APPLICATION_ERROR(-20005, 'ERROR: El plan ' || v_plan_nombre || ' solo permite ' || v_max || ' perfiles.');
    END IF;
END;
/
