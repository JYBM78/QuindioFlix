-- =======================================================================
-- TRANSACCIÓN 1 (ACTUALIZADA): Registro Completo con Referidos
-- =======================================================================
CREATE OR REPLACE PROCEDURE SP_TR_REGISTRO_COMPLETO (
    p_nombre IN VARCHAR2, 
    p_email IN VARCHAR2, 
    p_telefono IN VARCHAR2,
    p_id_plan IN NUMBER,
    p_fecha_nac IN DATE,
    p_ciudad IN VARCHAR2,
    p_monto IN NUMBER, 
    p_metodo IN VARCHAR2,
    p_id_referidor IN NUMBER DEFAULT NULL
) AS
    v_id_usuario NUMBER;
BEGIN
    SAVEPOINT sp_inicio;
    
    -- Usar la secuencia para obtener el ID de antemano para simplificar
    v_id_usuario := SEQ_USUARIOS.NEXTVAL;

    -- 1. Crear usuario
    INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan, estado_cuenta)
    VALUES (v_id_usuario, p_nombre, p_email, p_telefono, p_fecha_nac, p_ciudad, p_id_plan, 'ACTIVO');
    
    -- 2. Manejar Referencia
    IF p_id_referidor IS NOT NULL THEN
        INSERT INTO REFERIDOS (id_usuario_referidor, id_usuario_referido, beneficio_aplicado)
        VALUES (p_id_referidor, v_id_usuario, 'Y');
        
        -- Beneficio para el que refirió (Ej: Descuento registrado en auditoria o mensaje)
        DBMS_OUTPUT.PUT_LINE('Referencia registrada: Usuario ' || p_id_referidor || ' refirió a ' || v_id_usuario);
    END IF;

    -- 3. Crear perfil principal
    INSERT INTO PERFILES (id_perfil, id_usuario, nombre, tipo)
    VALUES (SEQ_PERFILES.NEXTVAL, v_id_usuario, 'Principal', 'ADULTO');
    
    -- 4. Registrar el pago
    INSERT INTO PAGOS (id_pago, id_usuario, monto, fecha, metodo_pago, estado_pago)
    VALUES (SEQ_PAGOS.NEXTVAL, v_id_usuario, p_monto, SYSDATE, p_metodo, 'EXITOSO');
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Transacción confirmada: Registro completo exitoso.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_inicio;
        DBMS_OUTPUT.PUT_LINE('Transacción abortada: ' || SQLERRM);
        RAISE;
END;
/
