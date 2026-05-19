REM 03_03_03: TOTALES INDEPENDIENTES CON GROUPING SETS
SET PAGESIZE 60;
SET FEEDBACK OFF;
SET LINESIZE 120;

COLUMN ciudad FORMAT A25 HEADING 'ENTIDAD (CIUDAD/CATEG)';
COLUMN total_reps FORMAT 9999 HEADING 'TOTAL REPRODUCCIONES';

PROMPT >> Reporte: Totales por Categoría y por Ciudad (GROUPING SETS)
SELECT 
    NVL(u.ciudad_residencia, cat.nombre) as ciudad, 
    COUNT(r.id_reproduccion) as total_reps
FROM REPRODUCCIONES r
JOIN PERFILES p ON r.id_perfil = p.id_perfil
JOIN USUARIOS u ON p.id_usuario = u.id_usuario
JOIN CONTENIDO con ON r.id_contenido = con.id_contenido
JOIN CATEGORIAS cat ON con.id_categoria = cat.id_categoria
GROUP BY GROUPING SETS (u.ciudad_residencia, cat.nombre)
ORDER BY total_reps DESC;

SET FEEDBACK ON;
