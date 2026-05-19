REM 03_02_01: MATRIZ DE USUARIOS POR CIUDAD Y PLAN (PIVOT)
SET PAGESIZE 50;
SET FEEDBACK OFF;
SET LINESIZE 120;

-- Formateo para que las columnas del PIVOT se vean bien
COLUMN ciudad_residencia FORMAT A20 HEADING 'CIUDAD';
COLUMN BASICO FORMAT 9999 HEADING 'BASICO';
COLUMN ESTANDAR FORMAT 9999 HEADING 'ESTANDAR';
COLUMN PREMIUM FORMAT 9999 HEADING 'PREMIUM';

PROMPT >> Matriz: Cantidad de usuarios por Ciudad y Plan
SELECT * FROM (
    SELECT u.ciudad_residencia, pl.nombre as plan
    FROM USUARIOS u
    JOIN PLANES pl ON u.id_plan = pl.id_plan
    WHERE u.estado_cuenta = 'ACTIVO'
)
PIVOT (
    COUNT(plan)
    FOR plan IN ('Básico' AS Basico, 'Estándar' AS Estandar, 'Premium' AS Premium)
)
ORDER BY ciudad_residencia;

SET FEEDBACK ON;
