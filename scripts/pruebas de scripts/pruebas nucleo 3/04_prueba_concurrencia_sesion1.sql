SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DE CONCURRENCIA: SESIÓN 1 (BLOQUEADOR)
PROMPT >> Este script bloqueará un registro temporalmente para su edición (Pessimistic Locking).
PROMPT >> TAN PRONTO inicie el proceso, debe correr '04_prueba_concurrencia_sesion2.sql' en OTRA ventana.
PROMPT >> Ingrese el ID del Usuario a bloquear (Recomendado: 1):
ACCEPT v_id_usu NUMBER PROMPT 'ID Usuario: '

DECLARE
    v_id_usuario NUMBER := &v_id_usu;
    v_usuario USUARIOS%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Solicitando bloqueo EXCLUSIVO de fila (SELECT ... FOR UPDATE)...');
    
    -- El bloqueo sucede aquí.
    SELECT * 
    INTO v_usuario
    FROM USUARIOS 
    WHERE id_usuario = v_id_usuario 
    FOR UPDATE;
    
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Bloqueo exitoso. Procesando lógica demorada (Duración: 15 segundos)...');
    DBMS_OUTPUT.PUT_LINE('>>> CORRA INMEDIATAMENTE EL SCRIPT DE LA SESIÓN 2 EN OTRA CONEXIÓN/VENTANA <<<');
    
    -- Simulamos un retraso
    DBMS_SESSION.SLEEP(15); -- En versiones Oracle antiguas es DBMS_LOCK.SLEEP(15);
    
    -- Efectuamos un cambio
    UPDATE USUARIOS SET id_plan = 2 WHERE id_usuario = v_id_usuario;
    
    -- Confirmar y liberar
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Actualización propia finalizada (Plan cambiado a 2) y COMMIT ejecutado.');
    DBMS_OUTPUT.PUT_LINE('SESIÓN 1: Bloqueo de fila liberado. La Sesión 2 ya puede continuar automáticamente.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('SESIÓN 1 ERROR: TRANSACCIÓN ABORTADA.');
        DBMS_OUTPUT.PUT_LINE('Detalle: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
END;
/
SET VERIFY ON;
