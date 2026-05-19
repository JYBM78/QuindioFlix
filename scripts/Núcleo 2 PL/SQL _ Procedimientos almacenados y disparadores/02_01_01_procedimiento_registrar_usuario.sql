REM 02_01_01: SP_REGISTRAR_USUARIO (VERSION REFORZADA CON REFERIDOS Y TELEFONO)
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SP_REGISTRAR_USUARIO(
    p_nombre VARCHAR2, 
    p_email VARCHAR2, 
    p_telefono VARCHAR2,
    p_id_plan NUMBER, 
    p_fecha_nac DATE, 
    p_ciudad VARCHAR2,
    p_metodo_pago VARCHAR2,
    p_password VARCHAR2,
    p_id_referidor NUMBER DEFAULT NULL
) AS
    v_cnt NUMBER;
    v_precio_original NUMBER;
    v_monto_final NUMBER;
    v_id_nuevo_usuario NUMBER;
    e_email_existe EXCEPTION;
BEGIN
    -- 1. Validar si el email ya existe
    SELECT COUNT(*) INTO v_cnt FROM USUARIOS WHERE email = p_email;
    IF v_cnt > 0 THEN RAISE e_email_existe; END IF;

    -- 2. Obtener precio base del plan
    SELECT precio_mensual INTO v_precio_original FROM PLANES WHERE id_plan = p_id_plan;

    -- 3. Calcular beneficio por referido (10% de descuento si es referido)
    v_monto_final := v_precio_original;
    IF p_id_referidor IS NOT NULL THEN
        -- Verificar que el referidor existe
        SELECT COUNT(*) INTO v_cnt FROM USUARIOS WHERE id_usuario = p_id_referidor;
        IF v_cnt > 0 THEN
            v_monto_final := v_precio_original * 0.9; -- 10% OFF
            DBMS_OUTPUT.PUT_LINE('Beneficio aplicado: 10% de descuento por referido.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Advertencia: El referidor no existe. Se cobrará tarifa plena.');
        END IF;
    END IF;

    -- 4. Crear cuenta de usuario con todos los campos
    v_id_nuevo_usuario := SEQ_USUARIOS.NEXTVAL;
    INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan, estado_cuenta, fecha_ultimo_pago, password)
    VALUES (v_id_nuevo_usuario, p_nombre, p_email, p_telefono, p_fecha_nac, p_ciudad, p_id_plan, 'ACTIVO', SYSDATE, p_password);

    -- 5. Registrar en la tabla de REFERIDOS si aplica
    IF p_id_referidor IS NOT NULL AND v_cnt > 0 THEN
        INSERT INTO REFERIDOS (id_usuario_referidor, id_usuario_referido, beneficio_aplicado)
        VALUES (p_id_referidor, v_id_nuevo_usuario, 'Y');
    END IF;

    -- 6. Crear perfil principal (ADULTO por defecto)
    INSERT INTO PERFILES (id_perfil, id_usuario, nombre, tipo)
    VALUES (SEQ_PERFILES.NEXTVAL, v_id_nuevo_usuario, 'Principal', 'ADULTO');

    -- 7. Registrar el pago inicial con el monto calculado
    INSERT INTO PAGOS (id_pago, id_usuario, monto, metodo_pago, estado_pago)
    VALUES (SEQ_PAGOS.NEXTVAL, v_id_nuevo_usuario, v_monto_final, p_metodo_pago, 'EXITOSO');
    
    DBMS_OUTPUT.PUT_LINE('Usuario ' || p_email || ' registrado exitosamente con ID ' || v_id_nuevo_usuario);

EXCEPTION
    WHEN e_email_existe THEN
        RAISE_APPLICATION_ERROR(-20001, 'ERROR: El email ' || p_email || ' ya se encuentra registrado.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'ERROR: El ID de plan ' || p_id_plan || ' no es válido.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20000, 'Error inesperado: ' || SQLERRM);
END;
/
