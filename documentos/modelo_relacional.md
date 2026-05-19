# Modelo Relacional - QuindioFlix (Normalizado 3FN)

Este modelo representa la transformación del MER a tablas relacionales, cumpliendo con la Tercera Forma Normal (3FN).

## Tablas y Estructura

### Core y Usuarios
1. **PLANES**
   - `id_plan`: NUMBER (PK)
   - `nombre`: VARCHAR2(50) (Standard, Premium, etc.)
   - `precio_mensual`: NUMBER(10,2)
   - `num_pantallas`: NUMBER(2)
   - `calidad_video`: VARCHAR2(20)
   - `max_perfiles`: NUMBER(2)

2. **USUARIOS**
   - `id_usuario`: NUMBER (PK)
   - `nombre`: VARCHAR2(100)
   - `email`: VARCHAR2(100) (Unique)
   - `telefono`: VARCHAR2(20)
   - `fecha_nacimiento`: DATE
   - `ciudad_residencia`: VARCHAR2(50)
   - `id_plan`: NUMBER (FK -> PLANES)
   - `estado_cuenta`: VARCHAR2(20) ('ACTIVO', 'INACTIVO')
   - `fecha_ultimo_pago`: DATE

3. **PERFILES**
   - `id_perfil`: NUMBER (PK)
   - `id_usuario`: NUMBER (FK -> USUARIOS)
   - `nombre`: VARCHAR2(50)
   - `avatar`: VARCHAR2(200)
   - `tipo`: VARCHAR2(20) ('ADULTO', 'INFANTIL')

### Contenido
4. **CATEGORIAS**
   - `id_categoria`: NUMBER (PK)
   - `nombre`: VARCHAR2(50) ('PELICULA', 'SERIE', etc.)

5. **GENEROS**
   - `id_genero`: NUMBER (PK)
   - `nombre`: VARCHAR2(50)

6. **CONTENIDO**
   - `id_contenido`: NUMBER (PK)
   - `titulo`: VARCHAR2(150)
   - `anio_lanzamiento`: NUMBER(4)
   - `duracion`: VARCHAR2(50)
   - `sinopsis`: CLOB
   - `clasificacion_edad`: VARCHAR2(5)
   - `fecha_agregado`: DATE
   - `es_original`: CHAR(1) ('Y', 'N')
   - `popularidad`: NUMBER DEFAULT 0
   - `id_categoria`: NUMBER (FK -> CATEGORIAS)
   - `id_empleado_resp`: NUMBER (FK -> EMPLEADOS)

7. **CONTENIDO_GENERO** (Intermedia M:N)
   - `id_contenido`: NUMBER (PK, FK -> CONTENIDO)
   - `id_genero`: NUMBER (PK, FK -> GENEROS)

8. **TEMPORADAS**
   - `id_temporada`: NUMBER (PK)
   - `id_contenido`: NUMBER (FK -> CONTENIDO)
   - `numero_temporada`: NUMBER(2)

9. **EPISODIOS**
   - `id_episodio`: NUMBER (PK)
   - `id_temporada`: NUMBER (FK -> TEMPORADAS)
   - `titulo`: VARCHAR2(150)
   - `duracion`: NUMBER (Minutos)
   - `numero_episodio`: NUMBER(3)

10. **RELACION_CONTENIDO**
    - `id_contenido_1`: NUMBER (PK, FK -> CONTENIDO)
    - `id_contenido_2`: NUMBER (PK, FK -> CONTENIDO)
    - `tipo_relacion`: VARCHAR2(50) ('SECUELA', 'PRECUELA', etc.)

### Actividad y Social
11. **REPRODUCCIONES**
    - `id_reproduccion`: NUMBER (PK)
    - `id_perfil`: NUMBER (FK -> PERFILES)
    - `id_contenido`: NUMBER (FK -> CONTENIDO)
    - `id_episodio`: NUMBER (FK -> EPISODIOS, Nullable)
    - `fecha_hora_inicio`: TIMESTAMP
    - `fecha_hora_fin`: TIMESTAMP
    - `dispositivo`: VARCHAR2(50)
    - `porcentaje_avance`: NUMBER(3)

12. **CALIFICACIONES**
    - `id_perfil`: NUMBER (PK, FK -> PERFILES)
    - `id_contenido`: NUMBER (PK, FK -> CONTENIDO)
    - `estrellas`: NUMBER(1) (1-5)
    - `resenia`: VARCHAR2(500)

13. **FAVORITOS**
    - `id_perfil`: NUMBER (PK, FK -> PERFILES)
    - `id_contenido`: NUMBER (PK, FK -> CONTENIDO)

14. **REFERIDOS**
    - `id_usuario_referidor`: NUMBER (FK -> USUARIOS)
    - `id_usuario_referido`: NUMBER (FK -> USUARIOS)
    - `beneficio_aplicado`: CHAR(1) ('Y', 'N')

15. **REPORTES**
    - `id_reporte`: NUMBER (PK)
    - `id_perfil_reporta`: NUMBER (FK -> PERFILES)
    - `id_contenido`: NUMBER (FK -> CONTENIDO)
    - `id_moderador`: NUMBER (FK -> EMPLEADOS)
    - `fecha`: TIMESTAMP
    - `descripcion`: VARCHAR2(500)
    - `estado`: VARCHAR2(20) ('PENDIENTE', 'RESUELTO')

### Organización y Finanzas
16. **DEPARTAMENTOS**
    - `id_depto`: NUMBER (PK)
    - `nombre`: VARCHAR2(50)
    - `id_jefe`: NUMBER (FK -> EMPLEADOS, Nullable)

17. **EMPLEADOS**
    - `id_empleado`: NUMBER (PK)
    - `nombre`: VARCHAR2(100)
    - `id_depto`: NUMBER (FK -> DEPARTAMENTOS)
    - `id_supervisor`: NUMBER (FK -> EMPLEADOS, Nullable)
    - `rol`: VARCHAR2(50)

18. **PAGOS**
    - `id_pago`: NUMBER (PK)
    - `id_usuario`: NUMBER (FK -> USUARIOS)
    - `fecha`: TIMESTAMP
    - `monto`: NUMBER(10,2)
    - `metodo_pago`: VARCHAR2(50)
    - `estado_pago`: VARCHAR2(20)
