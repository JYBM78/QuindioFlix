REM 03_01_02: INGRESOS TOTALES POR PLAN EN UN PERIODO
SET PAGESIZE 50;
SET FEEDBACK OFF;
SET LINESIZE 100;

COLUMN plan FORMAT A15;
COLUMN total_ingresos FORMAT $999,999,999 HEADING 'INGRESOS';

PROMPT >> Ingrese el Mes (MM) y el Anio (YYYY) (Ej: 03 y 2024)
SELECT pl.nombre as plan, SUM(pa.monto) as total_ingresos
FROM PLANES pl
JOIN USUARIOS u ON pl.id_plan = u.id_plan
JOIN PAGOS pa ON u.id_usuario = pa.id_usuario
WHERE TO_CHAR(pa.fecha, 'MM') = '&mes' AND TO_CHAR(pa.fecha, 'YYYY') = '&anio'
GROUP BY pl.nombre;

SET FEEDBACK ON;
