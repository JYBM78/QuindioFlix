# 🚀 Guía de Inicio — QuindioFlix Web App

Instrucciones rápidas para encender la aplicación web de QuindioFlix desde cero.

---

## Requisitos Previos

- **Python 3.10+** instalado en el sistema.
- **Oracle Database** encendida con el **Listener** activo.
- Haber ejecutado los scripts SQL del proyecto (Núcleos 0-5) al menos una vez.

---

## Paso 1 — Abrir la Terminal

Abre una terminal y navega a la carpeta `webapp/` del proyecto:

```bash
cd "/home/rami/Documentos/base de datos 2/proyecto/webapp"
```

---

## Paso 2 — Activar el Entorno Virtual (venv)

El entorno virtual contiene todas las dependencias necesarias (FastAPI, Uvicorn, oracledb, etc.).

```bash
source venv/bin/activate
```

> **¿Cómo sé que está activo?**  
> Verás el prefijo `(venv)` al inicio de la línea de comandos, por ejemplo:  
> `(venv) rami@equipo:~/proyecto/webapp$`

---

## Paso 3 — Iniciar el Servidor Web

```bash
uvicorn main:app --reload
```

Deberías ver un mensaje como este:

```
INFO:     Uvicorn running on http://127.0.0.1:8000 (Press CTRL+C to quit)
INFO:     Application startup complete.
```

---

## Paso 4 — Abrir en el Navegador

Con el servidor corriendo, abre tu navegador web y visita:

| Recurso | URL |
|---|---|
| **Página de Inicio (Admin/Login)** | [http://localhost:8000/](http://localhost:8000/) |
| **Acceso Directo Login** | [http://localhost:8000/app/signin.html](http://localhost:8000/app/signin.html) |
| **Panel Principal (Dashboard)** | [http://localhost:8000/app/index.html](http://localhost:8000/app/index.html) |
| **API - Estado de la BD** | [http://localhost:8000/api/status-db](http://localhost:8000/api/status-db) |


---

## Paso 5 — Detener el Servidor

Cuando termines de usar la aplicación, vuelve a la terminal y presiona:

```
Ctrl + C
```

Para desactivar el entorno virtual (opcional):

```bash
deactivate
```

---

## Resumen Rápido (copia y pega)

```bash
cd "/home/rami/Documentos/base de datos 2/proyecto/webapp"
source venv/bin/activate
uvicorn main:app --reload
```

---

## Solución de Problemas

| Problema | Causa Probable | Solución |
|---|---|---|
| `No se ha encontrado la orden uvicorn` | El venv no está activado | Ejecuta `source venv/bin/activate` primero |
| `No se puede conectar` en el navegador | El servidor no está corriendo | Ejecuta `uvicorn main:app --reload` |
| `Fallo al conectar con Oracle` en la API | La BD Oracle está apagada | Enciende Oracle y el Listener |
| `ModuleNotFoundError` | Falta algún paquete | Ejecuta `pip install -r requirements.txt` dentro del venv |
