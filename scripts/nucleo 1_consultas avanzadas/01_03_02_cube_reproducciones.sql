REM 03_03_02: ANALISIS MULTIDIMENSIONAL CON CUBE
SET PAGESIZE 60;
SET FEEDBACK OFF;
SET LINESIZE 120;

COLUMN categoria FORMAT A20 HEADING 'CATEGORIA';
COLUMN dispositivo FORMAT A15 HEADING 'DISPOSITIVO';
COLUMN total_reproducciones FORMAT 9999 HEADING 'REPRODUCCIONES';

PROMPT >> Reporte: Análisis Multidimensional de Reproducciones (CUBE)
SELECT 
    NVL(cat.nombre, '-- TODAS --') as categoria, 
    NVL(rep.dispositivo, '-- TODOS --') as dispositivo, 
    COUNT(*) as total_reproducciones
FROM REPRODUCCIONES rep
JOIN CONTENIDO con ON rep.id_contenido = con.id_contenido
JOIN CATEGORIAS cat ON con.id_categoria = cat.id_categoria
GROUP BY CUBE(cat.nombre, rep.dispositivo)
ORDER BY cat.nombre NULLS LAST, rep.dispositivo NULLS LAST;

SET FEEDBACK ON;
