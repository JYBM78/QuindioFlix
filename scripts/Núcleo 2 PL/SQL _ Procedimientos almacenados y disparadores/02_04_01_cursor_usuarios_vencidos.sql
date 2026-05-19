REM 02_04_01: CURSOR - REPORTE DE USUARIOS VENCIDOS (CON MONTO)
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SP_REPORTE_VENCIDOS AS
    -- 3.2.1 a) Cursor con nombre, email, plan, dias mora y monto adeudado
    CURSOR cur_vencidos IS
        SELECT 
            u.nombre, 
            u.email, 
            pl.nombre as plan_nombre, 
            ROUND(SYSDATE - u.fecha_ultimo_pago) as dias_mora,
            pl.precio_mensual as monto_base
        FROM USUARIOS u
        JOIN PLANES pl ON u.id_plan = pl.id_plan
        WHERE (SYSDATE - u.fecha_ultimo_pago) > 30 OR u.estado_cuenta = 'INACTIVO';
BEGIN
    DBMS_OUTPUT.PUT_LINE('REPORTE DE MOROSIDAD - QUINDIOFLIX');
    DBMS_OUTPUT.PUT_LINE('-----------------------------------');
    
    FOR rec IN cur_vencidos LOOP
        DBMS_OUTPUT.PUT_LINE('Usuario: ' || rec.nombre);
        DBMS_OUTPUT.PUT_LINE('Email: ' || rec.email);
        DBMS_OUTPUT.PUT_LINE('Plan: ' || rec.plan_nombre || ' | Mora: ' || rec.dias_mora || ' dias');
        DBMS_OUTPUT.PUT_LINE('Monto Adeudado: $' || rec.monto_base);
        DBMS_OUTPUT.PUT_LINE('-----------------------------------');
    END LOOP;
END;
/
