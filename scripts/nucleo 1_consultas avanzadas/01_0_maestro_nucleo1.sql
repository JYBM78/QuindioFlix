-- 01_NUCLEO1_MAESTRO.sql
-- Ejecuta todos los sub-reportes del Núcleo 1

PROMPT >> Iniciando ejecución de Reportes del Núcleo 1...

-- 3.1.1 Consultas Parametrizadas
@01_01_01_top10_ciudad.sql
@01_01_02_ingresos_periodo.sql
@01_01_03_promedio_genero.sql

-- 3.1.2 Reportes Analiticos (Pivot)
@01_02_01_usuarios_plan_ciudad.sql
@01_02_02_reproducciones_categoria_dispositivo.sql

-- 3.1.3 Agregacion Avanzada (Rollup/Cube/Grouping Sets)
@01_03_01_rollup_ingresos.sql
@01_03_02_cube_reproducciones.sql
@01_03_03_grouping_sets_totales.sql

-- 3.1.4 Vistas Materializadas
@01_04_01_vm_contenido_popular.sql
@01_04_02_vm_finanzas_mensuales.sql
@01_04_03_test_vistas.sql

-- 3.1.5 Fragmentacion
@01_05_01_fragmentacion_reproducciones.sql

PROMPT >> Todos los reportes del Núcleo 1 han sido ejecutados.
