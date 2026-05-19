REM 02_03_01: TRIGGER - VERIFICAR ESTADO DE CUENTA ANTES DE REPRODUCIR
CREATE OR REPLACE TRIGGER TRG_REP_CUENTA_ACTIVA
BEFORE INSERT ON REPRODUCCIONES
FOR EACH ROW
DECLARE
    v_estado VARCHAR2(20);
BEGIN
    SELECT u.estado_cuenta INTO v_estado
    FROM USUARIOS u
    JOIN PERFILES p ON u.id_usuario = p.id_usuario
    WHERE p.id_perfil = :NEW.id_perfil;
    
    IF v_estado != 'ACTIVO' THEN
        RAISE_APPLICATION_ERROR(-20004, 'La cuenta no esta activa. No se puede reproducir contenido.');
    END IF;
END;
/
