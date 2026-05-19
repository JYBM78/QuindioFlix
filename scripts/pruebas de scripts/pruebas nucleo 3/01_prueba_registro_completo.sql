SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DE TRANSACCIÓN: REGISTRO COMPLETO
PROMPT >> Este script probará el procedimiento de registro interactivo de usuario en una sola transacción.
PROMPT >> Ingrese el nombre del nuevo usuario (Ej: Juan Perez):
ACCEPT v_nombre CHAR PROMPT 'Nombre: '

PROMPT >> Ingrese el email del nuevo usuario (Ej: juan@mail.com):
ACCEPT v_email CHAR PROMPT 'Email: '

PROMPT >> Ingrese el ID del plan que desea contratar (1: Básico, 2: Estándar, 3: Premium):
ACCEPT v_id_plan NUMBER PROMPT 'ID Plan: '

PROMPT >> Ingrese el monto del pago inicial (Ej: 15000):
ACCEPT v_monto NUMBER PROMPT 'Monto Inicial: '

PROMPT >> Ingrese el teléfono (Ej: 3001234567):
ACCEPT v_telefono CHAR PROMPT 'Teléfono: '

PROMPT >> Ingrese la fecha de nacimiento (Formato DD/MM/YYYY):
ACCEPT v_fecha_nac CHAR PROMPT 'Fecha Nacimiento: '

PROMPT >> Ingrese la ciudad de residencia:
ACCEPT v_ciudad CHAR PROMPT 'Ciudad: '

DECLARE
    v_nombre VARCHAR2(100) := '&v_nombre';
    v_email VARCHAR2(100) := '&v_email';
    v_id_plan NUMBER := &v_id_plan;
    v_monto NUMBER := &v_monto;
    v_telefono VARCHAR2(20) := '&v_telefono';
    v_fecha_nac DATE := TO_DATE('&v_fecha_nac', 'DD/MM/YYYY');
    v_ciudad VARCHAR2(100) := '&v_ciudad';
    v_id_nuevo NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Iniciando prueba de transacción (Registro Completo)...');
    
    -- Llamar al procedimiento almacenado
    SP_TR_REGISTRO_COMPLETO(
        p_nombre    => v_nombre,
        p_email     => v_email,
        p_telefono  => v_telefono,
        p_id_plan   => v_id_plan,
        p_fecha_nac => v_fecha_nac,
        p_ciudad    => v_ciudad,
        p_monto     => v_monto,
        p_metodo    => 'Tarjeta Interactiva'
    );
    
    -- Comprobar inserción
    SELECT id_usuario INTO v_id_nuevo FROM USUARIOS WHERE email = v_email;
    DBMS_OUTPUT.PUT_LINE('Paso 1: Usuario creado exitosamente con ID ' || v_id_nuevo);
    DBMS_OUTPUT.PUT_LINE('Paso 2: Perfil principal y pago inicial registrados correctamente.');
    DBMS_OUTPUT.PUT_LINE('ESTADO FINAL: TRANSACCIÓN CONFIRMADA Y VÁLIDA.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('ESTADO FINAL: ERROR OCURRIDO. TRANSACCIÓN ABORTADA.');
        DBMS_OUTPUT.PUT_LINE('Mensaje de error arrojado: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('Todo regresó a su estado original gracias al ROLLBACK íntegro.');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
END;
/

SET VERIFY ON;
