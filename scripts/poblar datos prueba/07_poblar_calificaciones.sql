-- ==============================================================================
-- SCRIPT: 07_POBLAR_CALIFICACIONES
-- OBJETIVO: Generar datos de prueba para el reporte de Calificaciones por Género.
--           Inserta calificaciones aleatorias (1-5 estrellas) para varios
--           contenidos y perfiles.
-- ==============================================================================

SET AUTOCOMMIT ON;

PROMPT Insertando calificaciones de prueba...

-- Limpiar calificaciones previas para evitar duplicados si se corre varias veces
-- (Opcional, quitamos el DELETE si queremos acumular)
DELETE FROM CALIFICACIONES;

-- Insertar calificaciones variadas para diferentes contenidos
DECLARE
    -- Cursor para obtener Perfiles y Contenido
    CURSOR c_perfiles IS SELECT id_perfil FROM PERFILES FETCH FIRST 50 ROWS ONLY;
    CURSOR c_contenido IS SELECT id_contenido FROM CONTENIDO;
    
    v_estrellas NUMBER;
    v_resenia   VARCHAR2(200);
BEGIN
    FOR p IN c_perfiles LOOP
        FOR c IN c_contenido LOOP
            -- Solo calificar algunos (50% de probabilidad) para que sea realista
            IF DBMS_RANDOM.VALUE(0, 1) > 0.5 THEN
                v_estrellas := TRUNC(DBMS_RANDOM.VALUE(3, 6)); -- Calificaciones entre 3 y 5
                
                CASE v_estrellas
                    WHEN 5 THEN v_resenia := 'Excelente contenido, me encantó.';
                    WHEN 4 THEN v_resenia := 'Muy bueno, lo recomiendo.';
                    WHEN 3 THEN v_resenia := 'Está bien, pero podría mejorar.';
                    ELSE v_resenia := 'Interesante.';
                END CASE;

                INSERT INTO CALIFICACIONES (id_perfil, id_contenido, estrellas, resenia)
                VALUES (p.id_perfil, c.id_contenido, v_estrellas, v_resenia);
            END IF;
        END LOOP;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Se han generado calificaciones aleatorias exitosamente.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al poblar calificaciones: ' || SQLERRM);
END;
/

PROMPT Verificando inserción:
SELECT COUNT(*) AS total_calificaciones FROM CALIFICACIONES;

SELECT g.nombre AS genero, COUNT(*) as cantidad_calificaciones, ROUND(AVG(cal.estrellas), 2) as promedio
FROM CALIFICACIONES cal
JOIN CONTENIDO c ON cal.id_contenido = c.id_contenido
JOIN CONTENIDO_GENERO cg ON c.id_contenido = cg.id_contenido
JOIN GENEROS g ON cg.id_genero = g.id_genero
GROUP BY g.nombre;
