REM 02_02_01: FN_CALCULAR_MONTO (CON DESCUENTOS POR ANTIGUEDAD)
CREATE OR REPLACE FUNCTION FN_CALCULAR_MONTO(p_id_usuario NUMBER) RETURN NUMBER AS
    v_monto_base NUMBER;
    v_meses_antiguedad NUMBER;
    v_id_plan NUMBER;
BEGIN
    SELECT id_plan, MONTHS_BETWEEN(SYSDATE, fecha_nacimiento)/10 -- Simulamos antiguedad con fecha_nacimiento para pruebas
    INTO v_id_plan, v_meses_antiguedad FROM USUARIOS WHERE id_usuario = p_id_usuario;
    
    SELECT precio_mensual INTO v_monto_base FROM PLANES WHERE id_plan = v_id_plan;
    
    -- 3.2.3 a) Aplicar descuentos: 12 meses (10%), 24 meses (15%)
    IF v_meses_antiguedad >= 24 THEN 
        v_monto_base := v_monto_base * 0.85;
    ELSIF v_meses_antiguedad >= 12 THEN 
        v_monto_base := v_monto_base * 0.90;
    END IF;
    
    RETURN v_monto_base;
END;
/

PROMPT >> PRUEBA INTERACTIVA DE CALCULO DE PAGO
PROMPT >> Ingrese el ID del usuario (Ej: 1 o 2)
SELECT FN_CALCULAR_MONTO(&id_usuario) as monto_con_descuentos FROM DUAL;

SET FEEDBACK ON;
