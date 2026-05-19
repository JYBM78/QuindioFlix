REM 03_03_01: REPORTE DE INGRESOS CON ROLLUP (SUBTOTALES)
SET PAGESIZE 60;
SET FEEDBACK OFF;
SET LINESIZE 120;

COLUMN ciudad FORMAT A25 HEADING 'UBICACION/CIUDAD';
COLUMN plan FORMAT A15 HEADING 'PLAN';
COLUMN total FORMAT $99,999,999 HEADING 'TOTAL INGRESOS';

PROMPT >> Reporte: Ingresos con Subtotales por Ciudad y Plan (ROLLUP)
SELECT 
    NVL(u.ciudad_residencia, '>> TOTAL GENERAL <<') as ciudad, 
    NVL(pl.nombre, 'SUBTOTAL') as plan, 
    SUM(pa.monto) as total
FROM PAGOS pa
JOIN USUARIOS u ON pa.id_usuario = u.id_usuario
JOIN PLANES pl ON u.id_plan = pl.id_plan
GROUP BY ROLLUP(u.ciudad_residencia, pl.nombre)
ORDER BY u.ciudad_residencia NULLS LAST, pl.nombre NULLS LAST;

SET FEEDBACK ON;
