-- ==============================================================================
-- Script 06: Alimentación de Temporadas y Episodios
-- Objetivo: Poblar las tablas TEMPORADAS y EPISODIOS para las series existentes.
--           Vinculado a: 'Serie Animada' (ID: 2) y 'Aventuras SQL' (ID: 5).
-- ==============================================================================

SET SERVEROUTPUT ON;

DECLARE
    v_count NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('>> Iniciando alimentación de episodios...');

    -- 1. TEMPORADAS PARA 'Serie Animada' (id_contenido = 2)
    BEGIN
        SELECT COUNT(*) INTO v_count FROM TEMPORADAS WHERE id_contenido = 2 AND numero_temporada = 1;
        IF v_count = 0 THEN
            INSERT INTO TEMPORADAS (id_temporada, id_contenido, numero_temporada) VALUES (1, 2, 1);
            INSERT INTO TEMPORADAS (id_temporada, id_contenido, numero_temporada) VALUES (2, 2, 2);
        END IF;
    EXCEPTION WHEN OTHERS THEN NULL; END;

    -- 2. TEMPORADAS PARA 'Aventuras SQL' (id_contenido = 5)
    BEGIN
        SELECT COUNT(*) INTO v_count FROM TEMPORADAS WHERE id_contenido = 5 AND numero_temporada = 1;
        IF v_count = 0 THEN
            INSERT INTO TEMPORADAS (id_temporada, id_contenido, numero_temporada) VALUES (3, 5, 1);
        END IF;
    EXCEPTION WHEN OTHERS THEN NULL; END;

    -- 3. EPISODIOS PARA TEMPORADA 1 (Serie Animada)
    BEGIN
        -- Usamos bloques individuales o validación de existencia para evitar errores de PK
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 1, 1, 'El Inicio de la Aventura', 22, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 1);
        
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 2, 1, 'El Misterio del Bug', 24, 2 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 2);
        
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 3, 1, 'La Gran Optimización', 21, 3 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 3);
    END;

    -- 4. EPISODIOS PARA TEMPORADA 2 (Serie Animada)
    BEGIN
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 4, 2, 'El Retorno del Root', 23, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 4);
        
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 5, 2, 'Caché Infinito', 25, 2 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 5);
    END;

    -- 5. EPISODIOS PARA TEMPORADA 3 (Aventuras SQL - Temporada 1)
    BEGIN
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 6, 3, 'SELECT * FROM MUNDO', 45, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 6);
        
        INSERT INTO EPISODIOS (id_episodio, id_temporada, titulo, duracion, numero_episodio) 
        SELECT 7, 3, 'JOIN de Almas', 42, 2 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM EPISODIOS WHERE id_episodio = 7);
    END;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('>> Proceso de alimentación de episodios completado con éxito.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('>> ERROR: ' || SQLERRM);
END;
/
