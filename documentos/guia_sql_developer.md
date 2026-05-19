# Guía de Implementación en Oracle SQL Developer - QuindioFlix

Sigue estos pasos para cargar y ejecutar el proyecto correctamente en tu base de datos Oracle.

## Prerrequisitos
1.  Tener instalado **Oracle SQL Developer**.
2.  Tener acceso a una base de datos Oracle (Local o Remota).
3.  Asegurarte de tener los privilegios necesarios para crear tablas y roles (usualmente usuario `SYSTEM` o uno con `DBA`).

## Pasos para la Implementación

### 1. Crear una Conexión
1.  Abre SQL Developer.
2.  En el panel izquierdo (**Conexiones**), haz clic en el botón verde **+**.
3.  Configura los datos de tu base de datos (Nombre, Usuario, Contraseña, Host, Puerto, SID/Service Name).
4.  Haz clic en **Probar** y luego en **Conectar**.

### 2. Ejecutar los Scripts en Orden
Es **CRÍTICO** ejecutar los archivos en el orden numérico establecido para evitar errores de integridad referencial.

#### Orden de Ejecución:
1.  `01_creacion_tablas.sql`: Crea la estructura y secuencias.
2.  `02_insercion_datos.sql`: Carga los datos de prueba.
3.  **Núcleo 1**: Ejecutar `scripts/nucleo 1_consultas avanzadas/01_0_maestro_nucleo1.sql`.
4.  **Núcleo 2**: Ejecutar `scripts/Núcleo 2 PL/SQL _ Procedimientos almacenados y disparadores/02_0_maestro_nucleo2.sql`.
5.  `05_nucleo3_transacciones.sql`: Implementa la lógica transaccional.
6.  `06_nucleo4_indices.sql`: Crea los índices de rendimiento.
7.  `07_nucleo5_seguridad.sql`: Configura roles y seguridad.

### 3. Cómo Ejecutar un Script en SQL Developer
Para cada archivo de la carpeta `scripts/`:
1.  Arrastra el archivo `.sql` directamente al área de trabajo de SQL Developer o ve a **Archivo > Abrir**.
2.  Asegúrate de que la conexión correcta esté seleccionada en la esquina superior derecha del editor.
3.  **Presiona la tecla F5** (o el botón "Ejecutar Script" - el icono de la hoja con un play pequeño).
    - *Nota*: No uses Ctrl+Enter, ya que esto solo ejecuta la sentencia donde está el cursor. F5 ejecuta todo el archivo.
4.  Revisa el panel de **Salida de Script** (abajo) para confirmar que no haya errores (deben aparecer mensajes como "Table created", "PL/SQL procedure successfully completed").

### 4. Verificación Final
Después de ejecutar todos los scripts, puedes:
- Refrescar la pestaña **Tablas** en el panel de conexiones para ver las 17 tablas creadas.
- Ejecutar una consulta simple como `SELECT * FROM USUARIOS;` para verificar que los datos están ahí.
- Abrir la pestaña **Disparadores** (Triggers) y **Procedimientos** para ver la lógica de negocio compilada.

---
**Nota sobre Nucleo 5 (Seguridad):** 
El script `07_nucleo5_seguridad.sql` intenta crear usuarios nuevos. Si estás en una base de datos Oracle Cloud o con restricciones de tablespace, es posible que debas ajustar el comando `CREATE USER` para incluir `DEFAULT TABLESPACE users` o similar según tu configuración.
