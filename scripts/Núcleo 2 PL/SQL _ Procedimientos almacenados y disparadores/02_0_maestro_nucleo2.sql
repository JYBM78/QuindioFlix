REM 02_0_MAESTRO_NUCLEO2: COMPILACION DE LOGICA PL/SQL (ACTUALIZADO)
SET FEEDBACK ON;
SET SERVEROUTPUT ON;

PROMPT >> Iniciando compilacion de Objetos PL/SQL (Nucleo 2)...

-- 1. PROCEDIMIENTOS
@02_01_01_procedimiento_registrar_usuario.sql
@02_01_02_procedimiento_cambiar_plan.sql
@02_01_03_procedimiento_reporte_consumo.sql
@02_01_04_procedimiento_listar_contenido.sql

-- 2. FUNCIONES
@02_02_01_funcion_calcular_monto_pago.sql
@02_02_02_funcion_recomendacion_contenido.sql

-- 3. DISPARADORES (TRIGGERS)
@02_03_01_trigger_verificar_cuenta_activa.sql
@02_03_02_trigger_limite_perfiles.sql
@02_03_03_trigger_minimo_visto_calificar.sql
@02_03_04_trigger_actualizar_estado_pago.sql
@02_03_05_trigger_filtro_infantil.sql

-- 4. CURSORES / OTROS
@02_04_01_cursor_usuarios_vencidos.sql
@02_04_02_cursor_actualizar_popularidad.sql

PROMPT >> Todos los objetos del Nucleo 2 han sido compilados exitosamente.
