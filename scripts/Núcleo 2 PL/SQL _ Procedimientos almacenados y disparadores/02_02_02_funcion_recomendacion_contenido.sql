REM 02_02_02: FUNCION - RECOMENDACION DE CONTENIDO POR PERFIL
CREATE OR REPLACE FUNCTION FN_CONTENIDO_RECOMENDADO(p_id_perfil NUMBER) RETURN VARCHAR2 AS
    v_titulo VARCHAR2(150);
BEGIN
    SELECT titulo INTO v_titulo
    FROM (
        SELECT con.titulo
        FROM REPRODUCCIONES rep
        JOIN CONTENIDO con ON rep.id_contenido = con.id_contenido
        WHERE rep.id_perfil = p_id_perfil
        GROUP BY con.titulo
        ORDER BY COUNT(*) DESC
    ) WHERE ROWNUM = 1;
    RETURN v_titulo;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 'No hay recomendaciones aun.';
END;
/

PROMPT >> PRUEBA INTERACTIVA DE RECOMENDACION
PROMPT >> Ingrese el ID del Perfil para ver su pelicula/serie afin:
SELECT FN_CONTENIDO_RECOMENDADO(&id_perfil) as recomendacion FROM DUAL;

SET FEEDBACK ON;
