REM 03_04_01: VISTA MATERIALIZADA - CONTENIDO POPULAR
SET FEEDBACK OFF;

-- Reset de la vista
BEGIN
   EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW VM_CONTENIDO_POPULAR';
EXCEPTION
   WHEN OTHERS THEN NULL; 
END;
/

PROMPT >> Creando Vista Materializada: Contenido Popular
CREATE MATERIALIZED VIEW VM_CONTENIDO_POPULAR
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT 
    c.id_contenido, 
    c.titulo, 
    COUNT(r.id_reproduccion) as total_reproducciones, 
    ROUND(AVG(cal.estrellas), 2) as promedio_calificacion
FROM CONTENIDO c
LEFT JOIN REPRODUCCIONES r ON c.id_contenido = r.id_contenido
LEFT JOIN CALIFICACIONES cal ON c.id_contenido = cal.id_contenido
GROUP BY c.id_contenido, c.titulo;

PROMPT >> Vista VM_CONTENIDO_POPULAR creada correctamente.

PROMPT >> Vista Previa (Top 5 popular):
COLUMN titulo FORMAT A30;
SELECT * FROM VM_CONTENIDO_POPULAR WHERE ROWNUM <= 5;

SET FEEDBACK ON;
