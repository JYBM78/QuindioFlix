REM 03_02_02: MATRIZ DE REPRODUCCIONES POR CATEGORIA Y DISPOSITIVO (PIVOT)
SET PAGESIZE 50;
SET FEEDBACK OFF;
SET LINESIZE 120;

COLUMN categoria FORMAT A20 HEADING 'CATEGORIA';
COLUMN TV FORMAT 9999 HEADING 'TV';
COLUMN CELULAR FORMAT 9999 HEADING 'CELULAR';
COLUMN TABLET FORMAT 9999 HEADING 'TABLET';
COLUMN PC FORMAT 9999 HEADING 'PC';

PROMPT >> Matriz: Reproducciones por Categoria y Dispositivo
SELECT * FROM (
    SELECT cat.nombre as categoria, r.dispositivo
    FROM REPRODUCCIONES r
    JOIN CONTENIDO con ON r.id_contenido = con.id_contenido
    JOIN CATEGORIAS cat ON con.id_categoria = cat.id_categoria
)
PIVOT (
    COUNT(dispositivo)
    FOR dispositivo IN ('TV' AS TV, 'Celular' AS Celular, 'Tablet' AS Tablet, 'PC' AS PC)
)
ORDER BY categoria;

SET FEEDBACK ON;
