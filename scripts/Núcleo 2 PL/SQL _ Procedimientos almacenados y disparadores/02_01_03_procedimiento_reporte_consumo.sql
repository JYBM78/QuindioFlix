REM 02_01_03: SP_REPORTE_CONSUMO (BASADO EN GENEROS)
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SP_REPORTE_CONSUMO(p_id_usuario NUMBER, p_fecha_inicio DATE, p_fecha_fin DATE) AS
BEGIN
    DBMS_OUTPUT.PUT_LINE('REPORTE DE CONSUMO POR GENERO PARA USUARIO: ' || p_id_usuario);
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    FOR rec IN (
        SELECT g.nombre as genero, COUNT(r.id_reproduccion) as num_vistas, SUM(con.popularidad) as popularidad_total
        FROM PERFILES p
        JOIN REPRODUCCIONES r ON p.id_perfil = r.id_perfil
        JOIN CONTENIDO con ON r.id_contenido = con.id_contenido
        JOIN CONTENIDO_GENERO cg ON con.id_contenido = cg.id_contenido
        JOIN GENEROS g ON cg.id_genero = g.id_genero
        WHERE p.id_usuario = p_id_usuario 
          AND r.fecha_hora_inicio BETWEEN p_fecha_inicio AND p_fecha_fin
        GROUP BY g.nombre
        ORDER BY num_vistas DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Genero: ' || rec.genero || ' | Reproducciones: ' || rec.num_vistas);
    END LOOP;
END;
/

PROMPT >> PRUEBA INTERACTIVA DE REPORTE DE CONSUMO
PROMPT >> Ingrese ID Usuario e Intervalo (Ej: 1, 2024-01-01, 2024-12-31)
EXEC SP_REPORTE_CONSUMO(&id_usuario, TO_DATE('&fecha_inicio', 'YYYY-MM-DD'), TO_DATE('&fecha_fin', 'YYYY-MM-DD'));

SET FEEDBACK ON;
