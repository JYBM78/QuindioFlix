-- =======================================================================
-- TRANSACCIÓN 3: Eliminación de Cuenta
-- =======================================================================
-- Objetivo: Eliminar de manera segura y completa un usuario y todo su rastro 
-- (calificaciones, reportes, favoritos, reproducciones, perfiles, pagos).
-- Regla: Todo o nada (propiedad de atomicidad estricta). La eliminación 
-- de la cuenta requiere un orden estricto por dependencias (FK).
-- =======================================================================
-- ESTADOS DE LA TRANSACCIÓN DOCUMENTADOS:
-- - ACTIVA: Desde la ejecución del primer DELETE (en reproducciones) 
--   hasta el último (usuario).
-- - PARCIALMENTE CONFIRMADA: Cuando todos los comandos DELETE lograron 
--   ejecutarse, antes de aplicar el COMMIT.
-- - CONFIRMADA: Al ejecutar el COMMIT, los cambios se validan y hacen permanentes.
-- - FALLIDA: Si ocurre un error de violación de integridad referencial 
--   (ej. hijo huérfano), de sintaxis, o cualquier otra excepción.
-- - ABORTADA: Tras ejecutar el ROLLBACK total, recuperando toda la data 
--   que ya había sido borrada parcialmente por los primeros DELETE.
-- =======================================================================

CREATE OR REPLACE PROCEDURE SP_TR_ELIMINAR_CUENTA (
    p_id_usuario IN NUMBER
) AS
BEGIN
    -- => ESTADO: ACTIVA
    
    -- EL ORDEN ES CRÍTICO debido a restricciones de llaves foráneas.
    -- Se elimina de "abajo hacia arriba" en el árbol de dependencias.
    
    -- 1. Tablas en el nivel más bajo (dependen indirectamente de perfiles)
    DELETE FROM REPRODUCCIONES WHERE id_perfil IN (SELECT id_perfil FROM PERFILES WHERE id_usuario = p_id_usuario);
    DELETE FROM CALIFICACIONES WHERE id_perfil IN (SELECT id_perfil FROM PERFILES WHERE id_usuario = p_id_usuario);
    DELETE FROM FAVORITOS      WHERE id_perfil IN (SELECT id_perfil FROM PERFILES WHERE id_usuario = p_id_usuario);
    DELETE FROM REPORTES       WHERE id_perfil_reporta IN (SELECT id_perfil FROM PERFILES WHERE id_usuario = p_id_usuario);
    
    -- 2. Eliminar los perfiles (hijos directos de usuario)
    DELETE FROM PERFILES WHERE id_usuario = p_id_usuario;
    
    -- 3. Otras entidades que dependen directamente de usuario
    DELETE FROM PAGOS     WHERE id_usuario = p_id_usuario;
    DELETE FROM REFERIDOS WHERE id_usuario_referidor = p_id_usuario OR id_usuario_referido = p_id_usuario;
    
    -- 4. Finalmente, eliminar el padre (Usuario)
    DELETE FROM USUARIOS WHERE id_usuario = p_id_usuario;
    
    -- => ESTADO: PARCIALMENTE CONFIRMADA
    
    -- PUNTO DE COMMIT
    COMMIT;
    
    -- => ESTADO: CONFIRMADA
    DBMS_OUTPUT.PUT_LINE('Transacción confirmada: Cuenta con ID ' || p_id_usuario || ' eliminada completamente, junto con todos sus registros.');

EXCEPTION
    WHEN OTHERS THEN
        -- => ESTADO: FALLIDA
        
        -- PUNTO DE ROLLBACK TOTAL
        ROLLBACK;
        
        -- => ESTADO: ABORTADA
        DBMS_OUTPUT.PUT_LINE('Transacción abortada: Error eliminando cuenta ID ' || p_id_usuario || '. (ROLLBACK ejecutado). Integridad intacta.');
        RAISE;
END;
/

-- ==========================================
-- BLOQUE DE PRUEBAS DE LA TRANSACCIÓN
-- ==========================================
/*
SET SERVEROUTPUT ON;
BEGIN
    -- Intentar eliminar usuario 10 (Usar con cuidado, borra toda la información asociada)
    -- SP_TR_ELIMINAR_CUENTA(10);
    NULL;
END;
/
*/
