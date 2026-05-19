REM 02_03_04: TRG_PAGO_EXITO (ACTUALIZACION DE ESTADO)
CREATE OR REPLACE TRIGGER TRG_PAGO_EXITO
AFTER INSERT ON PAGOS
-- 3.2.5 d) Trigger a nivel de sentencia (pero actua sobre el usuario de la fila insertada)
BEGIN
    -- Nota: En Oracle, para ser a nivel de sentencia NO lleva "FOR EACH ROW"
    -- Usamos un UPDATE masivo o basado en la operacion
    UPDATE USUARIOS u
    SET u.estado_cuenta = 'ACTIVO', 
        u.fecha_ultimo_pago = SYSDATE
    WHERE u.id_usuario IN (SELECT id_usuario FROM PAGOS WHERE estado_pago = 'EXITOSO' AND TRUNC(fecha) = TRUNC(SYSDATE));
END;
/
