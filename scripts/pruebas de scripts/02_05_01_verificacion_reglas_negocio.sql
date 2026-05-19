-- =======================================================================
-- SCRIPT DE VERIFICACIÓN DE REGLAS DE NEGOCIO (REFORZADO)
-- =======================================================================
SET SERVEROUTPUT ON;
SET FEEDBACK OFF;

PROMPT >> INICIANDO VERIFICACIÓN DE REGLAS...

-- 1. PRUEBA DE REGISTRO CON REFERIDO Y BENEFICIO
PROMPT >> 1. Probando registro de 'Luis' referido por 'Andrés' (ID 1)...
BEGIN
    SP_REGISTRAR_USUARIO(
        p_nombre => 'Luis Referido',
        p_email => 'luis@test.com',
        p_telefono => '315777',
        p_id_plan => 3, -- PREMIUM ($34.900)
        p_fecha_nac => DATE '1992-08-15',
        p_ciudad => 'Cali',
        p_metodo_pago => 'Efectivo',
        p_id_referidor => 1
    );
END;
/

PROMPT >> Verificando monto del pago (debe tener 10% de descuento de 34900 = 31410)...
SELECT id_pago, monto, metodo_pago FROM PAGOS WHERE id_usuario = (SELECT id_usuario FROM USUARIOS WHERE email = 'luis@test.com');

-- 2. PRUEBA DE FILTRO DE CONTENIDO (ADULTO VS INFANTIL)
PROMPT >> 2. Listando contenido para Perfil Adulto (ID 1)...
EXEC SP_LISTAR_CONTENIDO_SEGURO(1);

PROMPT >> Listando contenido para Perfil Infantil (ID 2)...
EXEC SP_LISTAR_CONTENIDO_SEGURO(2);

-- 3. PRUEBA DE BLOQUEO DE REPRODUCCIÓN INFANTIL
PROMPT >> 3. Intentando que Perfil Infantil (ID 2) vea película +18 (ID 3)...
BEGIN
    INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, dispositivo)
    VALUES (SEQ_REPRODUCCIONES.NEXTVAL, 2, 3, 'Smart TV');
    DBMS_OUTPUT.PUT_LINE('ERROR: El trigger no bloqueó la reproducción.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('OK: Bloqueo exitoso. Mensaje: ' || SQLERRM);
END;
/

-- 4. PRUEBA DE LIMITE DE PERFILES
PROMPT >> 4. Intentando exceder límite de perfiles para usuario Luis (Plan Premium: 5)...
BEGIN
    FOR i IN 1..10 LOOP
        INSERT INTO PERFILES (id_perfil, id_usuario, nombre, tipo)
        VALUES (SEQ_PERFILES.NEXTVAL, (SELECT id_usuario FROM USUARIOS WHERE email = 'luis@test.com'), 'Perfil ' || i, 'ADULTO');
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('OK: Límite de perfiles detectado. Mensaje: ' || SQLERRM);
END;
/

PROMPT >> VERIFICACIÓN COMPLETADA.
SET FEEDBACK ON;
