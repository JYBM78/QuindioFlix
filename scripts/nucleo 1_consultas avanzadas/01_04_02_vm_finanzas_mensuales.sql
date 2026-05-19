REM 03_04_02: VISTA MATERIALIZADA - FINANZAS MENSUALES
SET FEEDBACK OFF;

-- Reset de la vista
BEGIN
   EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW VM_FINANZAS_MENSUALES';
EXCEPTION
   WHEN OTHERS THEN NULL; 
END;
/

PROMPT >> Creando Vista Materializada: Finanzas Mensuales
CREATE MATERIALIZED VIEW VM_FINANZAS_MENSUALES
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT 
    TO_CHAR(pa.fecha, 'YYYY-MM') as periodo, 
    u.ciudad_residencia, 
    pl.nombre as plan, 
    SUM(pa.monto) as total_ingresos
FROM PAGOS pa
JOIN USUARIOS u ON pa.id_usuario = u.id_usuario
JOIN PLANES pl ON u.id_plan = pl.id_plan
GROUP BY TO_CHAR(pa.fecha, 'YYYY-MM'), u.ciudad_residencia, pl.nombre;

PROMPT >> Vista VM_FINANZAS_MENSUALES creada correctamente.

PROMPT >> Vista Previa (Ingresos recientes):
COLUMN periodo FORMAT A10;
SELECT * FROM VM_FINANZAS_MENSUALES WHERE ROWNUM <= 5;

SET FEEDBACK ON;
