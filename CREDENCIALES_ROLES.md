# 🔐 Credenciales de Acceso por Rol — QuindioFlix

> Estas credenciales se usan en la pantalla de login de la webapp:  
> **http://localhost:8000/app/login.html**

---

## Usuario Principal (Dueño del Esquema)

| Usuario | Contraseña | Rol asignado | Acceso |
|---|---|---|---|
| `pablo` | `123456` | Administrador (fallback) | Todos los módulos |

---

## Usuarios Oracle del Núcleo 5 (Seguridad)

> ⚠️ Estos usuarios solo funcionan si ya ejecutaste el script  
> `scripts/Núcleo 5 Seguridad/05_01_01_creacion_roles_usuarios.sql` como **SYS/SYSTEM**.

| Usuario | Contraseña | Rol Oracle | Acceso en la Webapp |
|---|---|---|---|
| `USER_ADMIN` | `QuindioAdmin123` | `ROL_ADMIN` | Registro, Renovación, Reportes, Cambiar Plan, Catálogo |
| `USER_ANALISTA` | `QuindioAnalis123` | `ROL_ANALISTA` | Solo Reportes Financieros |
| `USER_SOPORTE` | `QuindioSopor123` | `ROL_SOPORTE` | Solo Cambiar Plan de Usuario (SP_CAMBIAR_PLAN) |
| `USER_CONTENIDO` | `QuindioCont123` | `ROL_CONTENIDO` | Solo Catálogo de Contenido y Estadísticas |

---

## ¿Qué ve cada rol?

| Módulo | Admin | Analista | Soporte | Contenido |
|---|:---:|:---:|:---:|:---:|
| 📝 Registrar Nuevo Usuario | ✅ | ❌ | ❌ | ❌ |
| 🔄 Renovación Mensual | ✅ | ❌ | ❌ | ❌ |
| 📊 Reportes Financieros | ✅ | ✅ | ❌ | ❌ |
| 🎧 Cambiar Plan (Soporte) | ✅ | ❌ | ✅ | ❌ |
| 🎬 Catálogo de Contenido | ✅ | ❌ | ❌ | ✅ |

---

## Profile de Seguridad (`PROF_QUINDIOFLIX`)

- Máximo **2 sesiones** simultáneas por usuario.
- Desconexión automática tras **15 minutos** de inactividad.
- Cuenta **bloqueada al 3er intento fallido** de contraseña.
- Bloqueo por **1 día** (o hasta desbloqueo manual del DBA).
