REM 02_03_05: TRG_CONTROL_ACCESO_INFANTIL (SEGURIDAD DE CONTENIDO)
CREATE OR REPLACE TRIGGER TRG_CONTROL_ACCESO_INFANTIL
BEFORE INSERT ON REPRODUCCIONES
FOR EACH ROW
DECLARE
    v_tipo_perfil VARCHAR2(20);
    v_clasificacion VARCHAR2(5);
BEGIN
    -- 1. Obtener tipo de perfil
    SELECT tipo INTO v_tipo_perfil FROM PERFILES WHERE id_perfil = :NEW.id_perfil;
    
    -- 2. Obtener clasificación del contenido
    SELECT clasificacion_edad INTO v_clasificacion FROM CONTENIDO WHERE id_contenido = :NEW.id_contenido;
    
    -- 3. Validar restriccion (TP, +7, +13 son permitidos para niños)
    IF v_tipo_perfil = 'INFANTIL' AND v_clasificacion NOT IN ('TP', '+7', '+13') THEN
        RAISE_APPLICATION_ERROR(-20010, 'ACCESO DENEGADO: El perfil INFANTIL no puede reproducir contenido ' || v_clasificacion);
    END IF;
END;
/
