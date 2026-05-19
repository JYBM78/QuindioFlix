# **Punto 3: Esquema de Almacenamiento y Gestión de Datos**

En QuindioFlix, la arquitectura de almacenamiento físico se ha diseñado bajo un esquema de **segregación de responsabilidades**, utilizando Tablespaces dedicados para optimizar el rendimiento de las consultas y garantizar la seguridad de los datos sensibles.

---

## **3.1 Definición de Tablespaces y Propiedades**

A continuación se detallan las propiedades físicas de los Tablespaces implementados en la base de datos Oracle:

| Tablespace | Estado | Tamaño Inicial | Autoextend | Max Size | Propósito |
|------------|--------|----------------|------------|----------|-----------|
| **TS_GENERAL** | ONLINE | 100 MB | ON (10M) | 2 GB | Tablas maestras y configuración. |
| **TS_CONTENIDO** | ONLINE | 200 MB | ON (20M) | 4 GB | Almacenamiento del catálogo multimedia. |
| **TS_PAGOS** | ONLINE | 150 MB | ON (15M) | 3 GB | Datos transaccionales financieros. |
| **TS_REPRODUCCIONES** | ONLINE | 500 MB | ON (50M) | 10 GB | Logs de consumo masivo (Particionado). |

---

## **3.2 Justificación de la Estrategia**

### **1. TS_GENERAL: Integridad y Rapidez**
**Tablas Asignadas:** `PLANES`, `USUARIOS`, `PERFILES`, `CATEGORIAS`, `GENEROS`, `DEPARTAMENTOS`, `EMPLEADOS`.
- **Justificación:** Estas tablas contienen los datos maestros que cambian con poca frecuencia pero se consultan constantemente (ej. validación de login y perfiles). Separarlas asegura que los bloqueos en tablas transaccionales pesadas no afecten la lectura de la configuración básica.

### **2. TS_CONTENIDO: Gestión de Volumen de Metadatos**
**Tablas Asignadas:** `CONTENIDO`, `TEMPORADAS`, `EPISODIOS`, `CONTENIDO_GENERO`, `RELACION_CONTENIDO`.
- **Justificación:** El catálogo de QuindioFlix crece secuencialmente. Al estar en un Tablespace dedicado, se pueden aplicar políticas de respaldo específicas para el catálogo y optimizar los índices de búsqueda por categorías.

### **3. TS_PAGOS: Seguridad y Auditoría (Aislamiento)**
**Tablas Asignadas:** `PAGOS`.
- **Justificación:** Por razones de seguridad y cumplimiento, los datos financieros se aíslan físicamente. Esto permite aplicar cifrado de datos (TDE) o controles de auditoría más estrictos únicamente sobre este archivo de datos, sin penalizar el rendimiento del resto del sistema.

### **4. TS_REPRODUCCIONES: Escalabilidad Basada en Particionamiento**
**Tablas Asignadas:** `REPRODUCCIONES`, `FAVORITOS`, `CALIFICACIONES`, `REPORTES`.
- **Justificación:** Es la tabla con mayor crecimiento (Big Data interno). Se ha implementado **Particionamiento por Rango** sobre la columna `fecha_hora_inicio`.
    - **Partición P2024:** Almacenada en un datafile del TS_REPRODUCCIONES para acceso rápido.
    - **Partición P_OLD:** Puede ser movida a un almacenamiento más lento (cold storage) en el futuro para ahorrar costos.

---

## **3.3 Scripts de Implementación (SQL)**

```sql
-- Ejemplo de creación de Tablespace Profesional
CREATE TABLESPACE TS_PAGOS
DATAFILE 'ts_pagos_01.dbf' 
SIZE 150M 
AUTOEXTEND ON NEXT 15M MAXSIZE 3G
EXTENT MANAGEMENT LOCAL
SEGMENT SPACE MANAGEMENT AUTO;

-- Asignación física al crear la tabla
CREATE TABLE PAGOS (
    id_pago NUMBER PRIMARY KEY,
    -- ... campos ...
) TABLESPACE TS_PAGOS;
```

---
**Conclusión:** Esta estrategia permite que QuindioFlix mantenga tiempos de respuesta consistentes para el usuario final, aislando el impacto de procesos pesados de reportería sobre las operaciones críticas de visualización.
