-- ==============================================================================
-- Script 3: Enriquecer Gráficas de Top
-- Objetivo: Añadir más diversidad de Contenido a la BD y simular historiales
--           masivos de reproducción de las ciudades cargadas previamente.
-- ==============================================================================

BEGIN
    -- 1. INSERTAMOS 8 NUEVOS CONTENIDOS PARA HACER MÁS ROBUSTO EL TOP 10
    -- Tratamos con bloques EXCEPTION por si se llega a ejecutar 2 veces evitar clave duplicada
    BEGIN INSERT INTO CONTENIDO VALUES (3, 'El Amanecer del Código', 2023, '130 min', 'Un thriller sobre hackers.', '+16', SYSDATE, 'Y', 50, 1, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (4, 'Drama en la Nube', 2024, '110 min', 'Drama corporativo tecnológico.', '+13', SYSDATE, 'N', 30, 3, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (5, 'Aventuras SQL', 2021, '90 min', 'Fantasía en bases de datos.', 'TP', SYSDATE, 'Y', 80, 2, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (6, 'Conexiones Perdidas', 2022, '120 min', 'Romance a distancia.', '+13', SYSDATE, 'N', 40, 1, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (7, 'Terror en el Servidor', 2023, '105 min', 'Miedo en el cuarto frío.', '+18', SYSDATE, 'Y', 60, 1, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (8, 'Podcast: Emprendimiento', 2024, '45 min', 'Música y Negocios.', 'TP', SYSDATE, 'N', 20, 5, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (9, 'Documental IA', 2024, '140 min', 'El auge de las máquinas.', 'TP', SYSDATE, 'N', 90, 3, 1); EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN INSERT INTO CONTENIDO VALUES (10, 'La Gran Caída', 2020, '115 min', 'Acción y Suspenso.', '+16', SYSDATE, 'Y', 70, 1, 1); EXCEPTION WHEN OTHERS THEN NULL; END;


    -- 2. ASIGNAMOS SUS RESPECTIVOS GÉNEROS
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (3, 4); EXCEPTION WHEN OTHERS THEN NULL; END; -- Suspenso
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (4, 3); EXCEPTION WHEN OTHERS THEN NULL; END; -- Drama
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (5, 2); EXCEPTION WHEN OTHERS THEN NULL; END; -- Comedia
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (6, 3); EXCEPTION WHEN OTHERS THEN NULL; END; -- Drama
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (7, 4); EXCEPTION WHEN OTHERS THEN NULL; END; -- Suspenso
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (8, 2); EXCEPTION WHEN OTHERS THEN NULL; END; -- Comedia
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (9, 3); EXCEPTION WHEN OTHERS THEN NULL; END; -- Drama
    BEGIN INSERT INTO CONTENIDO_GENERO VALUES (10, 1); EXCEPTION WHEN OTHERS THEN NULL; END; -- Acción

    -- 3. INYECTAMOS 5 REPRODUCCIONES AL AZAR A CADA UNO DE LOS 50 PERFILES REGIONALES
    -- Los perfiles que habíamos creado estaban en la franja del 5000 al 5049.
    
    FOR i IN 5000..5049 LOOP
        FOR j IN 1..5 LOOP
            INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
            VALUES (
                SEQ_REPRODUCCIONES.NEXTVAL, 
                i,                      -- ID del Perfil
                MOD(i + j * 7, 10) + 1, -- Fórmula matemática para seleccionar una película del 1 al 10 aleatoriamente (sin fallar)
                SYSDATE - MOD(i * j, 60), -- Fecha en los últimos 60 días
                CASE MOD(j, 3)
                    WHEN 0 THEN 'Smart TV'
                    WHEN 1 THEN 'Móvil'
                    WHEN 2 THEN 'Tablet'
                END,
                MOD(i * j, 100) + 1 -- Porcentaje visto de 1% a 100%
            );
        END LOOP;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Nuevas películas inyectadas y reproducciones masivas simuladas.');
END;
/
