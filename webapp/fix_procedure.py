import oracledb
import os

try:
    conn = oracledb.connect(user='pablo', password='123456', dsn='localhost:1521/XEPDB1')
    c = conn.cursor()
    
    # Simple and clean procedure code
    sql = """
CREATE OR REPLACE PROCEDURE SP_REGISTRAR_USUARIO_FINAL(
    p_nombre VARCHAR2, p_email VARCHAR2, p_telefono VARCHAR2,
    p_id_plan NUMBER, p_fecha_nac DATE, p_ciudad VARCHAR2,
    p_metodo_pago VARCHAR2, p_password VARCHAR2,
    p_id_referidor NUMBER DEFAULT NULL
) AS
    v_cnt NUMBER; v_precio_original NUMBER; v_monto_final NUMBER;
    v_id_nuevo_usuario NUMBER; e_email_existe EXCEPTION;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM USUARIOS WHERE email = p_email;
    IF v_cnt > 0 THEN RAISE e_email_existe; END IF;
    SELECT precio_mensual INTO v_precio_original FROM PLANES WHERE id_plan = p_id_plan;
    v_monto_final := v_precio_original;
    IF p_id_referidor IS NOT NULL THEN
        SELECT COUNT(*) INTO v_cnt FROM USUARIOS WHERE id_usuario = p_id_referidor;
        IF v_cnt > 0 THEN v_monto_final := v_precio_original * 0.9; END IF;
    END IF;
    v_id_nuevo_usuario := SEQ_USUARIOS.NEXTVAL;
    INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan, estado_cuenta, fecha_ultimo_pago, password)
    VALUES (v_id_nuevo_usuario, p_nombre, p_email, p_telefono, p_fecha_nac, p_ciudad, p_id_plan, 'ACTIVO', SYSDATE, p_password);
    IF p_id_referidor IS NOT NULL AND v_cnt > 0 THEN
        INSERT INTO REFERIDOS (id_usuario_referidor, id_usuario_referido, beneficio_aplicado)
        VALUES (p_id_referidor, v_id_nuevo_usuario, 'Y');
    END IF;
    INSERT INTO PERFILES (id_perfil, id_usuario, nombre, tipo)
    VALUES (SEQ_PERFILES.NEXTVAL, v_id_nuevo_usuario, 'Principal', 'ADULTO');
    INSERT INTO PAGOS (id_pago, id_usuario, monto, metodo_pago, estado_pago)
    VALUES (SEQ_PAGOS.NEXTVAL, v_id_nuevo_usuario, v_monto_final, p_metodo_pago, 'EXITOSO');
EXCEPTION
    WHEN e_email_existe THEN RAISE_APPLICATION_ERROR(-20001, 'Email dupl');
    WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20002, 'Plan inv');
    WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20000, 'Error: ' || SQLERRM);
END;
    """
    print("Compiling SP_REGISTRAR_USUARIO_FINAL...")
    c.execute(sql.strip())
    conn.commit()
    print("DONE.")
    c.close()
    conn.close()
except Exception as e:
    print(f"FAILED: {e}")
