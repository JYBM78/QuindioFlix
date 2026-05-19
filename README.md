# QuindioFlix - Proyecto Bases de Datos II

Este proyecto implementa el backend de base de datos para QuindioFlix, una plataforma de streaming.

## Estructura del Proyecto

- `documentos/`: Documentación original, plantillas, MER, Modelo Relacional y Guía de implementación.
- `scripts/`: Código SQL organizado por núcleos temáticos.
- `visualizacion_modelos.html`: Visualización gráfica premium de los modelos.
- `HISTORIAL_DESARROLLO.md`: Bitácora que documenta el progreso paso a paso de lo construido.

## Instrucciones de Ejecución

Los scripts deben ejecutarse en el siguiente orden en Oracle (SQL Developer o SQL*Plus):

0.  **Fundamentos de BD** - Ubicados en `scripts/Núcleo 0 Creación e Inicialización/`:
    - `01_creacion_tablas.sql`: Estructura y secuencias.
    - `02_insercion_datos.sql`: Datos de prueba.
1.  **Núcleo 1 (Reportes)** - Ubicados en `scripts/nucleo 1_consultas avanzadas/`:
    - `01_0_maestro_nucleo1.sql`: Ejecuta todos los del núcleo 1.
    - `01_01_01_top10_ciudad.sql`.
    - `01_01_02_ingresos_periodo.sql`.
    - `01_01_03_promedio_genero.sql`.
    - `01_02_01_usuarios_plan_ciudad.sql`.
    - `01_02_02_reproducciones_categoria_dispositivo.sql`.
    - `01_03_01_rollup_ingresos.sql`.
    - `01_03_02_cube_reproducciones.sql`.
    - `01_03_03_grouping_sets_totales.sql`.
    - `01_04_01_vm_contenido_popular.sql`.
    - `01_04_02_vm_finanzas_mensuales.sql`.
    - `01_04_03_test_vistas.sql`.
    - `01_05_01_fragmentacion_reproducciones.sql`.
    - `01_05_01_fragmentacion_reproducciones.sql`.
2.  **Núcleo 2 (PL/SQL)** - Ubicados en `scripts/Núcleo 2 PL/SQL _ Procedimientos almacenados y disparadores/`:
    - `02_0_maestro_nucleo2.sql`: Compila toda la lógica de negocio.
    - `02_01_01_procedimiento_registrar_usuario.sql`.
    - `02_03_01_trigger_verificar_cuenta_activa.sql`.
    - (Y el resto de sub-scripts de procedimientos, funciones y triggers).
3.  **Núcleo 3 (Transacciones)** - Ubicados en `scripts/Núcleo 3 Transacciones/`:
    - `03_01_01_tr_registro_completo.sql`
    - `03_01_02_tr_renovacion_mensual.sql`
    - `03_01_03_tr_eliminacion_cuenta.sql`
    - `03_02_01_concurrencia_actualizacion_plan.sql`
4.  **Núcleo 4 (Índices y Optimización)** - Ubicados en `scripts/Núcleo 4 Índices y Optimización/`:
    - `04_01_01_creacion_justificacion_indices.sql`
    - Pruebas de rendimiento en `scripts/pruebas de scripts/pruebas nucleo 4/01_prueba_analisis_rendimiento.sql`
5.  **Núcleo 5 (Seguridad)** - Ubicados en `scripts/Núcleo 5 Seguridad/`:
    - `05_01_01_creacion_roles_usuarios.sql` (**Se requiere permiso de SYS/SYSTEM**)
    - Guía de comprobación en `scripts/pruebas de scripts/pruebas nucleo 5/01_prueba_restricciones_roles.sql`

## Integrantes
- RAMI
- [Integrante 2]
- [Integrante 3]
