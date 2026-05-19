# **QuindioFlix: Plataforma de Streaming de Contenido Multimedia**

**Documento de Definición del Proyecto (DP)**

Versión 1.0

Preparado por:
RAMI

Universidad del Quindío
Facultad de Ingeniería de Sistemas y Computación
Armenia - Quindío
2026

**Historial de Revisiones**

| Fecha | Versión | Descripción | Autor |
|-------|---------|-------------|-------|
| 2026-03-24 | 1.0 | Versión inicial completa | RAMI |

**Objetivo**: *Definir el propósito del documento entregado*.
Este documento detalla la implementación técnica de la base de datos para QuindioFlix, incluyendo el modelo conceptual, lógico y físico, así como la lógica de negocio avanzada (PL/SQL) y seguridad.

## **OBJETIVOS DEL PROYECTO**

### **Objetivo General**
Diseñar e implementar una solución integral de base de datos robusta para la plataforma de streaming QuindioFlix, garantizando la escalabilidad, integridad y seguridad de la información.

### **Objetivos Específicos**
1.  **Modelado**: Construir el Modelo Entidad-Relación (MER) y realizar la transformación al Modelo Relacional normalizado hasta la 3FN.
2.  **Implementación Física**: Desarrollar los scripts SQL para la creación de objetos, garantizando el cumplimiento de restricciones de integridad y esquemas de almacenamiento eficientes.
3.  **Lógica de Negocio**: Implementar subprogramas PL/SQL (procedimientos, funciones, cursores y triggers) para automatizar procesos críticos como registros, renovaciones y validaciones.
4.  **Optimización**: Diseñar estrategias de indexación y fragmentación para mejorar el rendimiento en consultas masivas y reportes analíticos.
5.  **Seguridad**: Establecer un esquema de control de acceso basado en roles diferenciados (RBAC) y perfiles de recursos.

---

# **1. DESCRIPCIÓN DE LA EMPRESA**

QuindioFlix es una plataforma líder de streaming en Colombia que gestiona un catálogo multimedia híbrido (Películas, Series, Música, Podcasts). La empresa opera bajo un modelo de suscripción mensual con niveles diferenciados y permite la gestión personalizada de perfiles, sistema de referidos y control parental.

# **2. MODELO RELACIONAL**

El diseño relacional se enfoca en la flexibilidad del catálogo y la trazabilidad del consumo. Se han definido 17 tablas interconectadas que soportan la jerarquía de empleados, la estructura de temporadas/episodios y el historial transaccional de reproducciones y pagos.

*(Detalle completo disponible en los documentos técnicos adjuntos y visualización HTML)*

# **3. ESQUEMA DE ALMACENAMIENTO** 

Se ha implementado una estrategia de almacenamiento profesional utilizando **Tablespaces** dedicados para separar los datos maestros del historial transaccional:
-   **TS_PAGOS**: Aísla los datos financieros para mayor seguridad.
-   **TS_REPRODUCCIONES**: Utiliza particionamiento por rango para gestionar el alto volumen de registros de consumo por año.

## **3.1 Asignación Tablas a Tablespace**
Se han asignado las tablas según su frecuencia de acceso y volumen. `REPRODUCCIONES` se encuentra fragmentada para optimizar las consultas de historial de perfiles.

## **3.2 Prueba del Modelo**
El sistema ha sido validado con una carga inicial de datos asimétricos:
- **30** Usuarios con historial realista.
- **50** Perfiles con segmentación de edad.
- **200** Reproducciones con diversos estados de avance y dispositivos.
- **80** Pagos procesados con diferentes métodos.

# **4. ANÁLISIS DE VISTAS (CRUD) Y REPORTES** 

Se implementaron reportes avanzados de analítica:
-   **Vistas Materializadas**: Para reportes de contenido popular (calificaciones + vistas) y finanzas mensuales, mejorando el tiempo de respuesta en un 90%.
-   **Consultas Analíticas**: Uso de `PIVOT` para resúmenes de usuarios por ciudad y `ROLLUP/CUBE` para estadísticas de consumo por dispositivo.

# **5. ANÁLISIS DE ROLES Y PRIVILEGIOS**

Se implementó una matriz de acceso con 4 niveles de seguridad:
-   **Administrador**: Gestión total de la infraestructura.
-   **Analista**: Visualización de tendencias y reportes financieros.
-   **Soporte**: Operaciones sobre perfiles, planes y estados de cuenta.
-   **Contenido**: Administración exclusiva del catálogo y metadatos.

# **6. MÉTODOS PL/SQL IMPLEMENTADOS** 

La inteligencia del negocio reside en el servidor:
-   **Validación de Negocio**: Triggers que impiden calificar contenido no visto o exceder el límite de perfiles del plan.
-   **Automatización**: Procedimientos para renovaciones mensuales y registro atómico de nuevas cuentas.
-   **Cálculo Dinámico**: Funciones para aplicar descuentos por antigüedad y generar recomendaciones personalizadas.

# **7. CONCLUSIONES** 

El proyecto demuestra la capacidad de Oracle para gestionar reglas de negocio complejas mediante PL/SQL, asegurando que la integridad se mantenga desde la capa de persistencia. La implementación de índices estratégicos y fragmentación garantiza que QuindioFlix pueda escalar a miles de usuarios sin degradación de rendimiento.
