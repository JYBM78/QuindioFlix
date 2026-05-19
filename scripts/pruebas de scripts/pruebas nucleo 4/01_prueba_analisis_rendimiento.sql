-- =======================================================================
-- NÚCLEO 4: ANÁLISIS DE RENDIMIENTO Y OPTIMIZACIÓN
-- =======================================================================
-- Objetivo: R.A.3 Análisis de factores de calidad en base de datos.
-- Ejecutar una consulta pesada ANTES y DESPUÉS de habilitar un índice.
-- Se extraen los planes de ejecución (EXPLAIN PLAN) en ambos casos de 
-- manera interactiva para analizar su diferencia métrica.
-- =======================================================================
SET SERVEROUTPUT ON;

PROMPT >> PREPARANDO ENTORNO PARA SIMULACIÓN DE ESCENARIOS DE RENDIMIENTO...

-- Para que el test antes del índice sea real y simule un sistema virgen, 
-- debemos deshabilitar (hacer invisible) el índice inteligente que acabamos 
-- de crear de forma que el Optimizador de Oracle no lo encuentre.
ALTER INDEX idx_rep_perfil_fecha INVISIBLE;

PROMPT 
PROMPT >> ------------------------------------------------------------------
PROMPT >> FASE 1: ANÁLISIS ANTES DEL ÍNDICE (Deshabilitado / Modo Virgen)
PROMPT >> ------------------------------------------------------------------
PROMPT >> Toma captura de los resultados de este análisis para el documento.
PROMPT >> Instrucción interna ejecutando plan de costo...

EXPLAIN PLAN FOR
SELECT id_reproduccion, id_contenido, fecha_hora_inicio 
FROM REPRODUCCIONES
WHERE id_perfil = 105 
AND fecha_hora_inicio >= TO_TIMESTAMP('2024-01-01', 'YYYY-MM-DD')
ORDER BY fecha_hora_inicio DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

/*
ANÁLISIS TEÓRICO ESPERADO (ANTES - FASE 1):
- Operación (Operation): 'TABLE ACCESS FULL' sobre 'REPRODUCCIONES'.
- Impacto real: Como no hay mapas (índices), el motor está obligado a escanear
  absolutamente todos los bloques de memoria asignados a la tabla (así tenga 10 millones de filas)
  solo para encontrar las del id_perfil 105.
- Sort: Verás probablemente una instrucción muy costosa adicional llamada 'SORT ORDER BY' 
  para ordenar las fechas encontradas consumiendo ciclos de CPU.
*/

PROMPT
PROMPT >> APLICANDO OPTIMIZACIÓN (Re-activando y revelando el índice en el árbol B+)...
ALTER INDEX idx_rep_perfil_fecha VISIBLE;

PROMPT
PROMPT >> ------------------------------------------------------------------
PROMPT >> FASE 2: ANÁLISIS DESPUÉS DEL ÍNDICE (Optimización Activa)
PROMPT >> ------------------------------------------------------------------
PROMPT >> Toma la segunda captura fotográfica comparativa de esta operación.
PROMPT >> Generando nueva huella de costo del plan...

EXPLAIN PLAN FOR
SELECT id_reproduccion, id_contenido, fecha_hora_inicio 
FROM REPRODUCCIONES
WHERE id_perfil = 105 
AND fecha_hora_inicio >= TO_TIMESTAMP('2024-01-01', 'YYYY-MM-DD')
ORDER BY fecha_hora_inicio DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

/*
ANÁLISIS TEÓRICO ESPERADO (DESPUÉS - FASE 2):
- Operación (Operation): Se transformará mágica y limpiamente a un 'INDEX RANGE SCAN'.
- Table Access: Cambiará a 'TABLE ACCESS BY INDEX ROWID'.
- Impacto real: El optimizador encontró el atajo. Fue directamente a la dirección 
  física exacta en el disco del perfil 105 extrayendo únicamente los registros precisos.
- Costo y Tiempo: Tanto Bytes leídos, costo general y tiempo estimado deben haber
  caído a un tercio de su valor de la fase 1, dependiendo del volumen estático de prueba insertado.
*/
PROMPT >> ANÁLISIS DE PLANES FINALIZADO CORRECTAMENTE. 
