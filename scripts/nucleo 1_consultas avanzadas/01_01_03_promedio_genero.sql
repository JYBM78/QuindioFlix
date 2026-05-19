REM 03_01_03: CALIFICACION PROMEDIO POR CATEGORIA SEGUN GENERO
SET PAGESIZE 50;
SET FEEDBACK OFF;
SET LINESIZE 100;

COLUMN categoria FORMAT A20;
COLUMN promedio_calif FORMAT 9.99 HEADING 'PROMEDIO STARS';

PROMPT >> Ingrese el nombre del Genero (Ej: Accion, Comedia, Drama)
SELECT cat.nombre as categoria, ROUND(AVG(cal.estrellas), 2) as promedio_calif
FROM CATEGORIAS cat
JOIN CONTENIDO con ON cat.id_categoria = con.id_categoria
JOIN CALIFICACIONES cal ON con.id_contenido = cal.id_contenido
JOIN CONTENIDO_GENERO cg ON con.id_contenido = cg.id_contenido
JOIN GENEROS g ON cg.id_genero = g.id_genero
WHERE g.nombre = '&genero'
GROUP BY cat.nombre;

SET FEEDBACK ON;
