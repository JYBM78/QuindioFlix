-- ==============================================================================
-- Script 5: Poblamiento de Rendimiento de Equipo (RRHH)
-- Objetivo: Crear una base de datos de empleados (moderadores y gestores)
--           y generar actividades para poblar las gráficas de rendimiento.
-- ==============================================================================

BEGIN
    -- 1. INSERTAMOS VARIOS EMPLEADOS PARA TENER VARIEDAD EN LAS GRÁFICAS
    -- (Asumimos que el ID 1 ya existe por scripts previos)
    
    BEGIN INSERT INTO EMPLEADOS VALUES (2, 'Catalina Gómez', 'catalina@quindioflix.com', 'CONTENIDO', SYSDATE); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO EMPLEADOS VALUES (3, 'Roberto Díaz', 'roberto@quindioflix.com', 'SOPORTE', SYSDATE); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO EMPLEADOS VALUES (4, 'Julieta Ruiz', 'julieta@quindioflix.com', 'CONTENIDO', SYSDATE); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO EMPLEADOS VALUES (5, 'Marcos Peña', 'marcos@quindioflix.com', 'SOPORTE', SYSDATE); EXCEPTION WHEN OTHERS THEN NULL; END;

    -- 2. RE-ASIGNAMOS LA RESPONSABILIDAD DE LOS CONTENIDOS EXISTENTES
    -- Distribuimos las 10 películas/series entre los 3 empleados de contenido (1, 2 y 4)
    UPDATE CONTENIDO SET id_empleado_resp = 1 WHERE id_contenido IN (1, 4, 7);
    UPDATE CONTENIDO SET id_empleado_resp = 2 WHERE id_contenido IN (2, 5, 8, 10);
    UPDATE CONTENIDO SET id_empleado_resp = 4 WHERE id_contenido IN (3, 6, 9);

    -- 3. GENERAMOS REPORTES DE LA COMUNIDAD Y LOS ASIGNAMOS A MODERADORES (SOPORTE)
    -- Moderadores: 1 (ADMIN), 3 (Roberto), 5 (Marcos)
    
    FOR r IN 1..40 LOOP
        INSERT INTO REPORTES (id_reporte, id_perfil, id_contenido, id_moderador, motivo, descripcion, estado, fecha_reporte)
        VALUES (
            r,
            MOD(r, 50) + 5000, -- Perfiles de prueba
            MOD(r, 10) + 1,    -- Contenido de prueba
            CASE MOD(r, 3) 
                WHEN 0 THEN 1
                WHEN 1 THEN 3
                ELSE 5
            END,
            'Contenido Inadecuado',
            'Reporte automático de prueba #' || r,
            CASE WHEN MOD(r, 4) = 0 THEN 'PENDIENTE' ELSE 'RESUELTO' END,
            SYSDATE - MOD(r, 15)
        );
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Poblamiento de rendimiento de equipo completado (Moderadores y Publicadores).');
END;
/
