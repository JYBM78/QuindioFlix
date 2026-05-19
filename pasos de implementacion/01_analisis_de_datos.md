# Paso 01: Análisis de Datos - Reportes Gerenciales

Este documento detalla la implementación de reportes exhaustivos para la gerencia de QuindioFlix, cubriendo métricas de consumo, datos financieros y rendimiento del equipo de trabajo en el dashboard administrativo.

## Objetivos del Paso
1. **Métricas de Consumo:** Reportes por ciudad, categoría, género, dispositivo, plan y tiempo.
2. **Métricas Financieras:** Ingresos por ciudad e ingresos por plan.
3. **Rendimiento de Equipo:** Publicaciones por empleado y reportes resueltos por moderador.

## Cambios Propuestos

### 1. Backend (FastAPI - main.py)
Añadir endpoints para obtener los datos agregados desde Oracle DB:
- `/api/reportes/consumo?tipo=...`
- `/api/reportes/finanzas-ciudad`
- `/api/reportes/rendimiento-equipo`

### 2. Frontend (HTML/JS)
- **UI:** Añadir sub-pestañas en la sección de Análisis.
- **Lógica:** Implementar `initModuloAnalisis` en `app.js` para conectar con los nuevos endpoints y renderizar gráficos con Chart.js.

## Plan de Verificación
- Confirmar visualización de gráficos de barras para ingresos y consumo.
- Confirmar visualización de gráficos circulares para dispositivos y categorías.
- Validar que los datos mostrados correspondan a los registros reales en las tablas `REPRODUCCIONES`, `PAGOS`, `CONTENIDO` y `REPORTES`.
