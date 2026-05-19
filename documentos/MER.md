# Modelo Entidad-Relación (MER) - QuindioFlix

Este documento detalla las entidades, atributos y relaciones para la base de datos de QuindioFlix.

## Conceptos Principales

### Entidades y Atributos

- **Plan**: `id_plan` (PK), `nombre`, `precio_mensual`, `num_pantallas`, `calidad_video`, `max_perfiles`.
- **Usuario**: `id_usuario` (PK), `nombre`, `email` (Unique), `telefono`, `fecha_nacimiento`, `ciudad_residencia`, `id_plan` (FK), `estado_cuenta` ('ACTIVO', 'INACTIVO'), `fecha_ultimo_pago`.
- **Perfil**: `id_perfil` (PK), `id_usuario` (FK), `nombre`, `avatar`, `tipo` ('Adulto', 'Infantil').
- **Contenido**: `id_contenido` (PK), `titulo`, `año_lanzamiento`, `duracion`, `sinopsis`, `clasificacion_edad` ('TP', '+7', '+13', '+16', '+18'), `fecha_agregado`, `es_original` (Boolean), `popularidad` (Integer, default 0), `id_categoria` (FK), `id_empleado_resp` (FK).
- **Categoria**: `id_categoria` (PK), `nombre` ('Película', 'Serie', 'Documental', 'Música', 'Podcast').
- **Genero**: `id_genero` (PK), `nombre`.
- **Temporada**: `id_temporada` (PK), `id_contenido` (FK), `numero`.
- **Episodio**: `id_episodio` (PK), `id_temporada` (FK), `titulo`, `duracion`, `numero`.
- **Reproduccion**: `id_reproduccion` (PK), `id_perfil` (FK), `id_contenido` (FK), `id_episodio` (FK, Nullable), `fecha_hora_inicio`, `fecha_hora_fin`, `dispositivo`, `porcentaje_avance`.
- **Calificacion**: `id_perfil` (PK, FK), `id_contenido` (PK, FK), `estrellas` (1-5), `reseña`.
- **Favorito**: `id_perfil` (PK, FK), `id_contenido` (PK, FK).
- **Referido**: `id_usuario_referidor` (FK), `id_usuario_referido` (FK), `beneficio_aplicado` (Boolean).
- **Reporte**: `id_reporte` (PK), `id_perfil_reporta` (FK), `id_contenido` (FK), `id_moderador` (FK), `fecha`, `descripcion`, `estado_reporte` ('Pendiente', 'Resuelto').
- **Departamento**: `id_depto` (PK), `nombre`, `id_jefe` (FK).
- **Empleado**: `id_empleado` (PK), `nombre`, `id_depto` (FK), `id_supervisor` (FK), `rol`.
- **Pago**: `id_pago` (PK), `id_usuario` (FK), `fecha`, `monto`, `metodo_pago`, `estado_pago`.
- **Relacion_Contenido**: `id_cont_1` (PK, FK), `id_cont_2` (PK, FK), `tipo_relación` (Secuela, Precuela, Spin-off, etc.).

### Diagrama MER

```mermaid
erDiagram
    PLAN ||--o{ USUARIO : "tiene"
    USUARIO ||--o{ PERFIL : "posee"
    USUARIO ||--o{ PAGO : "realiza"
    USUARIO ||--o{ REFERIDO : "refiere/es referido"
    PERFIL ||--o{ REPRODUCCION : "realiza"
    PERFIL ||--o{ FAVORITO : "agrega"
    PERFIL ||--o{ CALIFICACION : "califica"
    PERFIL ||--o{ REPORTE : "reporta"
    CONTENIDO ||--o{ REPRODUCCION : "se reproduce"
    CONTENIDO ||--o{ FAVORITO : "es favorito"
    CONTENIDO ||--o{ CALIFICACION : "es calificado"
    CONTENIDO ||--o{ REPORTE : "es reportado"
    CONTENIDO ||--o{ TEMPORADA : "tiene"
    CONTENIDO ||--o{ RELACION_CONTENIDO : "se relaciona con"
    TEMPORADA ||--o{ EPISODIO : "contiene"
    CONTENIDO }o--o{ GENERO : "pertenece a"
    CATEGORIA ||--o{ CONTENIDO : "clasifica"
    DEPARTAMENTO ||--o{ EMPLEADO : "tiene"
    EMPLEADO ||--o{ EMPLEADO : "supervisa"
    EMPLEADO ||--o{ CONTENIDO : "responsable de"
    EMPLEADO ||--o{ REPORTE : "resuelve (moderador)"
```

## Reglas de Negocio Implementadas

1. **Restricción de Perfiles**: El número máximo de perfiles por cuenta depende del plan. (Ej: Básico: 2, Estándar: 3, Premium: 5).
2. **Acceso Infantil**: Perfiles infantiles solo acceden a contenido TP, +7, +13.
3. **Calificaciones**: Solo se puede calificar si se ha visto >50% del contenido.
4. **Estado de Cuenta**: Desactivación tras 30 días sin pago.
5. **Jerarquía**: Cada empleado tiene un supervisor (excepto el jefe máximo) dentro de su departamento.
6. **Contenido**: Series y podcasts tienen episodios; películas y música no (usualmente).
7. **Referidos**: Registro de quién refirió a quién para aplicar beneficios.
8. **Relación de Contenido**: Permite asociar secuelas, precuelas y remakes.
9. **Categoría**: Cada contenido debe pertenecer a una única categoría.
10. **Responsabilidad**: Un empleado de 'Contenido' es responsable de la publicación.
