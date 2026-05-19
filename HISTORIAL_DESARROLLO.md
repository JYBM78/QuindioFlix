# Historial de Desarrollo - Proyecto QuindioFlix

Este documento sirve como bitácora paso a paso de lo que se ha ido construyendo, refactorizando y modularizando a lo largo del desarrollo del proyecto.

## Fase 1: Estructura Base y Datos (Núcleo 0)
Todo fue ubicado en la carpeta principal `scripts/Núcleo 0 Creación e Inicialización/`:
- **Creación de tablas (`01_creacion_tablas.sql`)**: Se definió el Modelo Entidad-Relación y el Modelo Relacional con 20 tablas maestras y transaccionales, además de sus secuencias y restricciones (Primary Keys, Foreign Keys, Checks).
- **Inserción de datos (`02_insercion_datos.sql`)**: Se pobló la base de datos con registros de prueba para todas las tablas, garantizando la consistencia referencial y facilitando las pruebas.

## Fase 2: Núcleo 1 - Consultas Avanzadas y Analítica
Se modularizaron las consultas analíticas en la carpeta `scripts/nucleo 1_consultas avanzadas/`, incluyendo:
- Reportes con parámetros y variables de sustitución (Top 10 de contenido, Ingresos por periodo, etc).
- Agrupaciones avanzadas usando `PIVOT`, `ROLLUP`, `CUBE` y `GROUPING SETS`.
- Vistas Materializadas para optimización de reportes frecuentes.
- Fragmentación de particiones para las tablas de mayor volumen (Reproducciones).
- Se creó un script maestro `01_0_maestro_nucleo1.sql` para ejecutar todo este núcleo.

## Fase 3: Núcleo 2 - PL/SQL (Procedimientos, Funciones y Triggers)
Se modularizó la lógica de negocio en la carpeta `scripts/Núcleo 2 PL/SQL _ Procedimientos almacenados y disparadores/`:
- **Procedimientos Almacenados**: Registro de usuarios, perfiles, reportes de consumo.
- **Funciones**: Cálculo de ingresos generados por usuarios, motores de recomendación de contenido en base a reproducciones.
- **Triggers (Disparadores)**: Validaciones de cuentas activas antes de permitir reproducciones, reglas de limitación en calificaciones (1 a 5), y restricciones lógicas como edad permitida para contenido de adultos.
- **Cursores**: Identificación estructurada de usuarios con planes vencidos.

## Fase 4: Núcleo 3 - Transacciones y Concurrencia
Se estructuró la gestión transaccional separada en la carpeta `scripts/Núcleo 3 Transacciones/`:
- **Registro de Usuario (`03_01_01_tr_registro_completo.sql`)**: Transacción estricta ("todo o nada") documentando estados (Activa, Parcialmente Confirmada, Confirmada, Fallida, Abortada).
- **Renovación Mensual (`03_01_02_tr_renovacion_mensual.sql`)**: Implementación del uso de `SAVEPOINT` dentro de bucles de cursores para permitir rollback parcial de iteraciones fallidas (aislamiento de fallos) sin abortar las existosas.
- **Eliminación de Cuenta (`03_01_03_tr_eliminacion_cuenta.sql`)**: Orden estricto de borrado en cascada manual validando restricciones FK de abajo hacia arriba.
- **Concurrencia (`03_02_01_concurrencia_actualizacion_plan.sql`)**: Documentación y simulación técnica de bloqueo pesimista en Oracle con `SELECT ... FOR UPDATE` simulando dos sesiones concurrentes queriendo modificar un mismo registro, evidenciando cómo el motor evita el problema de actualización perdida (*Lost Update*).

## Organización de Pruebas Interactivas
Se reestructuró la carpeta `scripts/pruebas de scripts/` para mantener un orden lógico por núcleo:
- `pruebas nucleo 2/`: Contiene interacciones para disparadores y cursores.
- `pruebas nucleo 3/`: Scripts con uso de `ACCEPT` y `PROMPT` para simular las tres transacciones de base de datos desde la consola de SQL*Plus / SQL Developer, capturando y controlando los estados transaccionales mediante `DBMS_OUTPUT`. Adicionalmente, se generaron scripts interactivos separados para la prueba de concurrencia (`04_prueba_concurrencia_sesion1.sql` y `04_prueba_concurrencia_sesion2.sql`), de manera que puedas correr cada uno en una ventana distinta del SQL Developer para observar el bloqueo en tiempo real.

---

## Fase 5: Núcleo 4 - Índices y Optimización de Rendimiento
Se estructuró la creación de índices y estrategias de análisis de costos de procesamiento de CPU en la nueva carpeta `scripts/Núcleo 4 Índices y Optimización/`, contando con sus pruebas explícitas en `scripts/pruebas de scripts/pruebas nucleo 4/`:
- **Creación de Índices (`04_01_01_creacion_justificacion_indices.sql`)**: Se añadieron 4 índices clave en `REPRODUCCIONES`, `USUARIOS`, `CONTENIDO` y `PAGOS` debidamente justificados en sus comentarios basados en las consultas de mayor impacto de rendimiento en lecturas de BTree.
- **Análisis de Rendimiento (`01_prueba_analisis_rendimiento.sql`)**: Se diseñó una prueba interactiva en consola manejando comandos de DML y DDL mezclados con `EXPLAIN PLAN` y `DBMS_XPLAN.DISPLAY`. Esta herramienta simula e imprime de forma guiada los dos escenarios documentales: El "Antes" (sufriendo un `TABLE ACCESS FULL`) y el "Después" (optimizando mediante un `INDEX RANGE SCAN`), para cumplir con la evidencia de reducción de costos requerida por la rúbrica.

---

## Fase 6: Núcleo 5 - Seguridad y Administración de BD
Se delimitó el acceso y protección de la infraestructura creando los roles y limitadores de sistema en la carpeta `scripts/Núcleo 5 Seguridad/`:
- **Roles y Profiles (`05_01_01_creacion_roles_usuarios.sql`)**: Se habilitó el `RESOURCE_LIMIT` de lado del sistema y se creó el perfil global `PROF_QUINDIOFLIX` que bloquea sesiones concurrentes, tiempos de inactividad, y protege la cuenta contra ataques de fuerza bruta. Asimismo, se declararon 4 roles organizacionales (`ROL_ADMIN`, `ROL_ANALISTA`, `ROL_SOPORTE` y `ROL_CONTENIDO`) dotados estrictamente con el principio militar de "Mínimo Privilegio" (Controlando acceso a lectura vs escritura tabla por tabla). 
- **Pruebas de Restricción y Ciberseguridad (`01_prueba_restricciones_roles.sql`)**: Se suministró una guía documentada interactiva en la carpeta de *Pruebas de scripts* con comandos pre-armados explícitamente diseñados para evidenciar los rechazos de Oracle y las interceptaciones de red (`ORA-01031` y `ORA-00942`) bajo cada suplantación de identidad ilegítima.

---
*Fin Documental: El proyecto base ha completado satisfactoriamente todas sus fases (Núcleos 1 a 5).*
