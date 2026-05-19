REM 03_01_01: TOP 10 CONTENIDO MAS VISTO EN UNA CIUDAD
SET PAGESIZE 50;
SET FEEDBACK OFF;
SET LINESIZE 120;

-- Formateo de columnas para mejor visualizacion
COLUMN titulo FORMAT A40;
COLUMN total_reproducciones FORMAT 9999 HEADING 'REPRODUCCIONES';

PROMPT >> Ingrese la ciudad para el reporte (Ej: Armenia, Pereira, Manizales)
SELECT * FROM (
    SELECT c.titulo, COUNT(r.id_reproduccion) as total_reproducciones
    FROM CONTENIDO c
    JOIN REPRODUCCIONES r ON c.id_contenido = r.id_contenido
    JOIN PERFILES p ON r.id_perfil = p.id_perfil
    JOIN USUARIOS u ON p.id_usuario = u.id_usuario
    WHERE u.ciudad_residencia = '&ciudad'
    GROUP BY c.titulo
    ORDER BY total_reproducciones DESC
) WHERE ROWNUM <= 10;

SET FEEDBACK ON;
