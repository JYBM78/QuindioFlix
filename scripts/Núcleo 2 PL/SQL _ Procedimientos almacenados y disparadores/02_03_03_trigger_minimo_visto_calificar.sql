REM 02_03_03: TRIGGER - VALIDAR VISTO MINIMO (50%) PARA CALIFICAR
CREATE OR REPLACE TRIGGER TRG_VALIDAR_CALIF
BEFORE INSERT ON CALIFICACIONES
FOR EACH ROW
DECLARE
    v_visto NUMBER;
BEGIN
    SELECT MAX(porcentaje_avance) INTO v_visto
    FROM REPRODUCCIONES
    WHERE id_perfil = :NEW.id_perfil AND id_contenido = :NEW.id_contenido;
    
    IF v_visto IS NULL OR v_visto < 50 THEN
        RAISE_APPLICATION_ERROR(-20006, 'Debe haber visto al menos el 50% del contenido para calificar.');
    END IF;
END;
/
