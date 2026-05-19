-- =======================================================================
-- TRANSACCIÓN 2: Renovación Mensual
-- =======================================================================
-- Objetivo: Procesar pagos de renovación para múltiples usuarios activos, 
-- verificando el vencimiento de su plan actual.
-- Regla: Usar un SAVEPOINT para aislar fallos, de modo que si un usuario 
-- falla (por ej. error al registrar pago), no se pierdan las renovaciones 
-- procedentes de los usuarios procesados anteriormente.
-- =======================================================================
-- ESTADOS DE LA TRANSACCIÓN (Analizados por cada iteración del ciclo):
-- - ACTIVA: Al iniciar las operaciones DML para el usuario actual.
-- - PARCIALMENTE CONFIRMADA: Cuando se inserta el pago y se actualiza 
--   el registro del usuario, a la espera del COMMIT global.
-- - FALLIDA: Si ocurre un error al procesar la renovación del usuario actual.
-- - ABORTADA (Parcial): Se ejecuta ROLLBACK TO al SAVEPOINT del usuario 
--   actual que falló, revirtiendo sólo los cambios de esa iteración.
-- - CONFIRMADA (Global): COMMIT al final del proceso, consolida las 
--   renovaciones de todos los usuarios procesados con éxito.
-- =======================================================================

CREATE OR REPLACE PROCEDURE SP_TR_RENOVACION_MENSUAL AS
    -- El cursor obtiene a los usuarios que requieren renovación (sólo ACTIVOS)
    CURSOR cur_usuarios IS 
        SELECT id_usuario, id_plan 
        FROM USUARIOS 
        WHERE estado_cuenta = 'ACTIVO';
        
    v_precio_plan PLANES.precio_mensual%TYPE;
    v_procesados NUMBER := 0;
    v_fallidos NUMBER := 0;
BEGIN
    -- Iterar sobre cada usuario que cumple la condición
    FOR rec IN cur_usuarios LOOP
        BEGIN
            -- DEFINICIÓN DEL PUNTO DE GUARDADO (SAVEPOINT individual por ciclo)
            SAVEPOINT sp_usuario_actual;
            
            -- => ESTADO: ACTIVA (para el registro del usuario en curso)
            
            -- Obtener precio del plan actual del usuario
            SELECT precio_mensual 
            INTO v_precio_plan 
            FROM PLANES 
            WHERE id_plan = rec.id_plan;
            
            -- Generar el registro del pago correspondiente al precio del plan
            INSERT INTO PAGOS (id_pago, id_usuario, monto, fecha, metodo_pago, estado_pago)
            VALUES (SEQ_PAGOS.NEXTVAL, rec.id_usuario, v_precio_plan, SYSDATE, 'Sistema Automatizado', 'EXITOSO');
            
            -- Actualizar fecha de último pago en el usuario
            UPDATE USUARIOS 
            SET fecha_ultimo_pago = SYSDATE 
            WHERE id_usuario = rec.id_usuario;
            
            -- => ESTADO: PARCIALMENTE CONFIRMADA 
            -- (Para este registro individual, pendiente del COMMIT global que está fuera del loop)
            v_procesados := v_procesados + 1;
            
        EXCEPTION
            WHEN OTHERS THEN
                -- => ESTADO: FALLIDA (ocurrió error al procesar a este usuario específico)
                
                -- PUNTO DE ROLLBACK PARCIAL
                ROLLBACK TO sp_usuario_actual;
                
                -- => ESTADO: ABORTADA (Revierte la iteración, pero la transacción global continúa)
                v_fallidos := v_fallidos + 1;
                DBMS_OUTPUT.PUT_LINE('Error: Falló renovación para usuario ID ' || rec.id_usuario || '. Ignorando y continuando con el siguiente...');
        END;
    END LOOP;
    
    -- PUNTO DE COMMIT
    COMMIT;
    
    -- => ESTADO: CONFIRMADA (Múltiples registros guardados en lote de forma definitiva)
    DBMS_OUTPUT.PUT_LINE('Renovación Masiva Finalizada. Procesados con éxito: ' || v_procesados || '. Tuvieron fallos: ' || v_fallidos);
END;
/

-- ==========================================
-- BLOQUE DE PRUEBAS DE LA TRANSACCIÓN
-- ==========================================
/*
SET SERVEROUTPUT ON;
BEGIN
    SP_TR_RENOVACION_MENSUAL;
END;
/
*/
