import os
import uuid
from fastapi import FastAPI, Header, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import RedirectResponse
from pydantic import BaseModel
from typing import Optional, List
from database import get_connection, get_connection_for_user, get_user_roles, DB_USER

# ============================================================
# INSTANCIA DE LA APLICACIÓN
# ============================================================
app = FastAPI(
    title="QuindioFlix API Backend",
    description="Capa intermedia para comunicar el Frontend estático con Oracle DB"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Servir archivos estáticos del frontend
public_dir = os.path.join(os.path.dirname(__file__), "public")
app.mount("/app", StaticFiles(directory=public_dir, html=True), name="public")

# ============================================================
# ALMACÉN DE SESIONES EN MEMORIA
# ============================================================
active_sessions = {}

# Mapeo de roles Oracle → módulos permitidos
ROLE_CONFIG = {
    "ROL_ADMIN": {
        "label": "Administrador",
        "modulos": ["registro", "renovacion", "reportes", "cambiar-plan", "catalogo"]
    },
    "ROL_ANALISTA": {
        "label": "Analista",
        "modulos": ["reportes"]
    },
    "ROL_SOPORTE": {
        "label": "Soporte al Cliente",
        "modulos": ["cambiar-plan"]
    },
    "ROL_CONTENIDO": {
        "label": "Gestor de Contenido",
        "modulos": ["catalogo"]
    },
    "ROL_SUSCRIPTOR": {
        "label": "Suscriptor QuindioFlix",
        "modulos": ["catalogo", "perfiles", "renovacion"]
    }
}

DEFAULT_ADMIN_USER = DB_USER.upper() if DB_USER else "PABLO"


def identify_role(roles_list: list, username: str) -> str:
    user_up = username.upper()
    for role in ["ROL_ADMIN", "ROL_ANALISTA", "ROL_SOPORTE", "ROL_CONTENIDO"]:
        if role in roles_list:
            return role
    if user_up == DEFAULT_ADMIN_USER or user_up == "PABLO":
        return "ROL_ADMIN"
    return "ROL_ADMIN"


def get_session(authorization: str = None):
    if not authorization:
        return None
    token = authorization.replace("Bearer ", "").strip()
    return active_sessions.get(token)


def get_session_connection(session: dict):
    """Retorna una conexión activa basada en el rol de la sesión."""
    if session["rol"] == "ROL_SUSCRIPTOR":
        # Los suscriptores usan la conexión administrativa general
        return get_connection()
    else:
        # Los admins/analistas usan sus propias credenciales Oracle
        conn, _ = get_connection_for_user(session["usuario"], session["password"])
        if conn and session["usuario"].upper() != DEFAULT_ADMIN_USER:
            try:
                cursor = conn.cursor()
                cursor.execute(f"ALTER SESSION SET CURRENT_SCHEMA = {DEFAULT_ADMIN_USER}")
                cursor.close()
            except Exception as e:
                print(f"Error al cambiar esquema para {session['usuario']}: {e}")
        return conn


def require_session(authorization: str):
    session = get_session(authorization)
    if not session:
        raise HTTPException(status_code=401, detail="Sesión requerida")
    return session


def require_modulo(session: dict, modulo: str):
    if modulo not in ROLE_CONFIG.get(session["rol"], {}).get("modulos", []):
        raise HTTPException(status_code=403, detail=f"Tu rol no tiene acceso al módulo '{modulo}'")


# ============================================================
# ENDPOINTS PÚBLICOS (Suscripción y Otros)
# ============================================================

class PublicRegistroRequest(BaseModel):
    nombre: str
    email: str
    telefono: str
    id_plan: int
    fecha_nac: str
    ciudad: str
    metodo_pago: str
    password: str
    id_referidor: Optional[int] = None

@app.get("/api/public/planes")
def listar_planes_publicos():
    """Lista planes para el formulario de registro público."""
    conn = get_connection()
    if not conn: return {"status": "error", "mensaje": "Error de conexión"}
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT id_plan, nombre, precio_mensual, num_pantallas, calidad_video, max_perfiles FROM PLANES ORDER BY id_plan")
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        if conn: conn.close()
        return {"status": "error", "mensaje": str(e)}

@app.post("/api/public/registro")
def registro_publico(req: PublicRegistroRequest):
    """Endpoint para que nuevos suscriptores se registren (Implementación directa por bloqueo de SP)."""
    conn = get_connection()
    if not conn: return {"status": "error", "mensaje": "Error de conexión"}
    try:
        cursor = conn.cursor()
        
        # 1. Validar email
        cursor.execute("SELECT COUNT(*) FROM USUARIOS WHERE email = :1", [req.email])
        if cursor.fetchone()[0] > 0:
            return {"status": "error", "mensaje": f"El email {req.email} ya está registrado."}
        
        # 2. Obtener precio del plan
        cursor.execute("SELECT precio_mensual FROM PLANES WHERE id_plan = :1", [req.id_plan])
        row_plan = cursor.fetchone()
        if not row_plan:
            return {"status": "error", "mensaje": "El plan seleccionado no es válido."}
        precio_original = row_plan[0]
        
        # 3. Calcular beneficio
        monto_final = precio_original
        referido_valido = False
        if req.id_referidor:
            cursor.execute("SELECT COUNT(*) FROM USUARIOS WHERE id_usuario = :1", [req.id_referidor])
            if cursor.fetchone()[0] > 0:
                monto_final = precio_original * 0.9 # 10% OFF
                referido_valido = True

        # 4. Insertar Usuario
        cursor.execute("SELECT SEQ_USUARIOS.NEXTVAL FROM DUAL")
        id_nuevo_usuario = cursor.fetchone()[0]
        
        sql_usu = """
            INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan, estado_cuenta, fecha_ultimo_pago, password)
            VALUES (:1, :2, :3, :4, TO_DATE(:5, 'YYYY-MM-DD'), :6, :7, 'ACTIVO', SYSDATE, :8)
        """
        cursor.execute(sql_usu, [id_nuevo_usuario, req.nombre, req.email, req.telefono, req.fecha_nac, req.ciudad, req.id_plan, req.password])

        # 5. Registrar Referido
        if referido_valido:
            cursor.execute("INSERT INTO REFERIDOS (id_usuario_referidor, id_usuario_referido, beneficio_aplicado) VALUES (:1, :2, 'Y')", [req.id_referidor, id_nuevo_usuario])

        # 6. Crear Perfil
        cursor.execute("INSERT INTO PERFILES (id_perfil, id_usuario, nombre, tipo) VALUES (SEQ_PERFILES.NEXTVAL, :1, 'Principal', 'ADULTO')", [id_nuevo_usuario])

        # 7. Registrar Pago
        cursor.execute("INSERT INTO PAGOS (id_pago, id_usuario, monto, metodo_pago, estado_pago) VALUES (SEQ_PAGOS.NEXTVAL, :1, :2, :3, 'EXITOSO')", [id_nuevo_usuario, monto_final, req.metodo_pago])

        conn.commit()
        cursor.close()
        conn.close()
        return {"status": "success", "mensaje": "¡Bienvenido! Tu cuenta ha sido creada exitosamente."}
    except Exception as e:
        if conn: conn.rollback(); conn.close()
        return {"status": "error", "mensaje": f"Error en registro: {str(e)}"}

# ============================================================
# ENDPOINTS DE AUTENTICACIÓN
# ============================================================

class LoginRequest(BaseModel):
    usuario: str
    password: str

@app.get("/api/status-db")
def status_db():
    """Verifica la salud de la conexión Oracle y retorna versión."""
    conn = get_connection()
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT banner FROM v$version FETCH FIRST 1 ROWS ONLY")
        row = cursor.fetchone()
        version = row[0] if row else "Desconocida"
        cursor.close()
        conn.close()
        return {"status": "success", "version_db": version}
    except Exception as e:
        if conn: conn.close()
        return {"status": "error", "mensaje": str(e)}


@app.get("/")
def root():
    return RedirectResponse(url="/app/signin.html")


@app.post("/api/login")
def login(req: LoginRequest):
    # 1. Intentar conexión directa a Oracle (Para Usuarios de BD / Admins)
    conn, error_msg = get_connection_for_user(req.usuario, req.password)
    rol = None
    usuario_display = req.usuario.upper()

    if conn:
        # Es un usuario de base de datos
        roles = get_user_roles(conn)
        rol = identify_role(roles, req.usuario)
        conn.close()
    else:
        # 2. Intentar buscar en la tabla USUARIOS (Para Suscriptores Públicos)
        # Usamos la conexión administrativa del servidor
        admin_conn = get_connection()
        if admin_conn:
            try:
                cursor = admin_conn.cursor()
                cursor.execute("SELECT nombre FROM USUARIOS WHERE email = :1 AND password = :2", [req.usuario, req.password])
                row = cursor.fetchone()
                if row:
                    rol = "ROL_SUSCRIPTOR"
                    usuario_display = row[0]
                cursor.close()
                admin_conn.close()
            except Exception as e:
                print(f"Error en login de suscriptor: {e}")
                admin_conn.close()

    if not rol:
        raise HTTPException(status_code=401, detail="Credenciales inválidas o cuenta no encontrada")

    # Crear sesión
    token = str(uuid.uuid4())
    config = ROLE_CONFIG.get(rol, ROLE_CONFIG["ROL_ADMIN"])
    active_sessions[token] = {
        "usuario": req.usuario, # El identificador (Email o Username DB)
        "display_name": usuario_display,
        "password": req.password,
        "rol": rol,
    }

    return {
        "status": "success",
        "token": token,
        "usuario": usuario_display,
        "rol": rol,
        "rol_label": config["label"],
        "modulos": config["modulos"]
    }


@app.post("/api/logout")
def logout(authorization: str = Header(default=None)):
    if authorization:
        token = authorization.replace("Bearer ", "").strip()
        active_sessions.pop(token, None)
    return {"status": "success", "mensaje": "Sesión cerrada."}


@app.get("/api/session")
def check_session(authorization: str = Header(default=None)):
    session = get_session(authorization)
    if not session:
        raise HTTPException(status_code=401, detail="No hay sesión activa")
    
    rol = session["rol"]
    config = ROLE_CONFIG.get(rol, ROLE_CONFIG["ROL_ADMIN"])
    return {
        "status": "success",
        "usuario": session["usuario"].upper(),
        "rol": rol,
        "rol_label": config["label"],
        "modulos": config["modulos"]
    }

# ============================================================
# ENDPOINT: PERFILES (Gestión y Selección)
# ============================================================

class PerfilCreateRequest(BaseModel):
    nombre: str
    avatar: str
    tipo: str # ADULTO o INFANTIL

@app.post("/api/perfiles/crear")
def crear_perfil(req: PerfilCreateRequest, authorization: str = Header(default=None)):
    session = require_session(authorization)
    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    
    try:
        cursor = conn.cursor()
        
        # 1. Obtener id_usuario (por email o por username si es admin)
        # Si es suscriptor, el email está en session["usuario"]
        # Si es admin, necesitamos saber a qué usuario le creamos el perfil (por ahora asumimos el admin mismo para demo)
        usuario_id = None
        if session["rol"] == "ROL_SUSCRIPTOR":
            cursor.execute("SELECT id_usuario FROM USUARIOS WHERE email = :1", [session["usuario"]])
            res = cursor.fetchone()
            if res: usuario_id = res[0]
        else:
            # Fallback para admins: buscamos el primer usuario que coincida o creamos para el sistema
            cursor.execute("SELECT id_usuario FROM USUARIOS FETCH FIRST 1 ROWS ONLY")
            res = cursor.fetchone()
            if res: usuario_id = res[0]

        if not usuario_id:
            return {"status": "error", "mensaje": "Usuario no encontrado en la tabla USUARIOS"}

        # 2. Insertar perfil (El trigger validará el límite del plan)
        sql = """
            INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
            VALUES (SEQ_PERFILES.NEXTVAL, :1, :2, :3, :4)
        """
        cursor.execute(sql, [usuario_id, req.nombre, req.avatar, req.tipo])
        conn.commit()
        
        cursor.close()
        conn.close()
        return {"status": "success", "mensaje": f"¡Perfil '{req.nombre}' creado exitosamente!"}
    except Exception as e:
        if conn: conn.close()
        # Manejar error de trigger de límite (ORA-20005)
        msg = str(e)
        if "ORA-20005" in msg:
            msg = msg.split("ORA-20005: ")[1].split("\n")[0]
        return {"status": "error", "mensaje": msg}


@app.get("/api/session/perfiles")
def listar_perfiles_sesion(authorization: str = Header(default=None)):
    """Busca perfiles asociados al usuario autenticado."""
    session = require_session(authorization)
    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    
    try:
        cursor = conn.cursor()
        datos = []

        if session["rol"] == "ROL_SUSCRIPTOR":
            # Para suscriptores: Buscar por email exacto (que es el 'usuario' en sesión)
            sql = """
                SELECT p.id_perfil, p.nombre, p.avatar, p.tipo
                FROM PERFILES p
                JOIN USUARIOS u ON p.id_usuario = u.id_usuario
                WHERE u.email = :1
                ORDER BY p.id_perfil
            """
            cursor.execute(sql, [session["usuario"]])
        else:
            # Para Oracle Users (Admins, etc): Buscar por patrón de nombre o Admin bypass
            search_pattern = session["usuario"].upper().replace("USER_", "")
            if search_pattern == "PABLO": search_pattern = "ANDRÉS"
            sql = """
                SELECT p.id_perfil, p.nombre, p.avatar, p.tipo
                FROM PERFILES p
                JOIN USUARIOS u ON p.id_usuario = u.id_usuario
                WHERE UPPER(u.nombre) LIKE :1 || '%'
                OR :1 = 'ADMIN'
                ORDER BY p.id_perfil
            """
            cursor.execute(sql, [search_pattern])

        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        
        # Fallback si no hay perfiles (para que la UI no se rompa)
        if not datos:
            datos = [
                {"ID_PERFIL": 0, "NOMBRE": "Principal", "AVATAR": "avatar1.png", "TIPO": "ADULTO"}
            ]

        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        if conn: conn.close()
        return {"status": "error", "mensaje": str(e)}


# ============================================================
# MÓDULO: REGISTRO DE USUARIOS (ADMIN)
# ============================================================

class RegistroRequest(BaseModel):
    nombre: str
    email: str
    telefono: str
    id_plan: int
    fecha_nac: str  # YYYY-MM-DD
    ciudad: str
    monto_pago_inicial: float
    metodo_pago: str
    id_referidor: Optional[int] = None


@app.post("/api/transacciones/registro")
def registrar_usuario_completo(req: RegistroRequest, authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "registro")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        sql = """
            BEGIN
                SP_TR_REGISTRO_COMPLETO(:1, :2, :3, :4, TO_DATE(:5, 'YYYY-MM-DD'), :6, :7, :8, :9);
            END;
        """
        cursor.execute(sql, [
            req.nombre, req.email, req.telefono, req.id_plan, 
            req.fecha_nac, req.ciudad, req.monto_pago_inicial, req.metodo_pago, req.id_referidor
        ])
        cursor.close()
        conn.close()
        return {"status": "success", "mensaje": f"¡Registro exitoso! Usuario {req.email} creado."}
    except Exception as e:
        return {"status": "error", "mensaje": f"Error: {e}"}


# ============================================================
# MÓDULO: RENOVACIÓN (ADMIN)
# ============================================================

@app.post("/api/transacciones/renovar-mensualidad")
def renovacion_masiva(authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "renovacion")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        cursor.callproc("SP_TR_RENOVACION_MENSUAL")
        cursor.close()
        conn.close()
        return {"status": "success", "mensaje": "¡Renovación completada!"}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


# ============================================================
# MÓDULO: REPORTES (ADMIN, ANALISTA)
# ============================================================

@app.get("/api/reportes/ingresos-periodo")
def obtener_ingresos_periodo(
    fecha_inicio: str = '2024-01-01',
    fecha_fin: str = '2026-12-31',
    authorization: str = Header(default=None)
):
    session = require_session(authorization)
    require_modulo(session, "reportes")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        sql = """
            SELECT TO_CHAR(TRUNC(fecha, 'MM'), 'YYYY-MM') AS MES, SUM(monto) AS TOTAL_INGRESOS
            FROM PAGOS
            WHERE fecha >= TO_DATE(:1, 'YYYY-MM-DD') AND fecha <= TO_DATE(:2, 'YYYY-MM-DD')
            AND estado_pago = 'EXITOSO'
            GROUP BY TRUNC(fecha, 'MM')
            ORDER BY MES
        """
        cursor.execute(sql, [fecha_inicio, fecha_fin])
        column_names = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(column_names, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/top10-ciudad")
def obtener_top10_ciudad(ciudad: str, authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}
    try:
        cursor = conn.cursor()
        # Basado en 01_01_01_top10_ciudad.sql
        sql = """
            SELECT c.titulo, COUNT(r.id_reproduccion) as num_reproducciones
            FROM REPRODUCCIONES r
            JOIN CONTENIDO c ON r.id_contenido = c.id_contenido
            JOIN PERFILES p ON r.id_perfil = p.id_perfil
            JOIN USUARIOS u ON p.id_usuario = u.id_usuario
            WHERE UPPER(u.ciudad_residencia) = UPPER(:1)
            GROUP BY c.titulo
            ORDER BY num_reproducciones DESC
            FETCH FIRST 10 ROWS ONLY
        """
        cursor.execute(sql, [ciudad])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/ingresos-plan")
def obtener_ingresos_plan(mes: int, anio: int, authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}
    try:
        cursor = conn.cursor()
        # Basado en 01_01_02_ingresos_periodo.sql
        sql = """
            SELECT pl.nombre as plan, SUM(pa.monto) as total_recaudado
            FROM PAGOS pa
            JOIN USUARIOS u ON pa.id_usuario = u.id_usuario
            JOIN PLANES pl ON u.id_plan = pl.id_plan
            WHERE EXTRACT(MONTH FROM pa.fecha) = :1
              AND EXTRACT(YEAR FROM pa.fecha) = :2
              AND pa.estado_pago = 'EXITOSO'
            GROUP BY pl.nombre
        """
        cursor.execute(sql, [mes, anio])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/calificacion-genero")
def obtener_calificacion_genero(genero: str, authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}
    try:
        cursor = conn.cursor()
        # Basado en 01_01_03_promedio_genero.sql
        sql = """
            SELECT cat.nombre as categoria, ROUND(AVG(cal.estrellas), 2) as promedio
            FROM CALIFICACIONES cal
            JOIN CONTENIDO c ON cal.id_contenido = c.id_contenido
            JOIN CATEGORIAS cat ON c.id_categoria = cat.id_categoria
            JOIN CONTENIDO_GENERO cg ON c.id_contenido = cg.id_contenido
            JOIN GENEROS g ON cg.id_genero = g.id_genero
            WHERE UPPER(g.nombre) = UPPER(:1)
            GROUP BY cat.nombre
        """
        cursor.execute(sql, [genero])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/listado-generos")
def listar_generos_reportes(authorization: str = Header(default=None)):
    """Retorna los géneros disponibles para los filtros de reportes."""
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT nombre FROM GENEROS ORDER BY nombre")
        datos = [{"nombre": row[0]} for row in cursor.fetchall()]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        if conn: conn.close()
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/consumo")
def obtener_reporte_consumo(
    tipo: str, 
    fecha_inicio: str = '2024-01-01', 
    fecha_fin: str = '2026-12-31',
    authorization: str = Header(default=None)
):
    """Reportes de consumo dinámicos: ciudad, categoria, genero, dispositivo, plan, periodo."""
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}
    
    queries = {
        "ciudad": """
            SELECT u.ciudad_residencia as etiqueta, COUNT(r.id_reproduccion) as valor
            FROM REPRODUCCIONES r
            JOIN PERFILES p ON r.id_perfil = p.id_perfil
            JOIN USUARIOS u ON p.id_usuario = u.id_usuario
            WHERE r.fecha_hora_inicio >= TO_DATE(:1, 'YYYY-MM-DD') AND r.fecha_hora_inicio <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY u.ciudad_residencia ORDER BY valor DESC
        """,
        "categoria": """
            SELECT cat.nombre as etiqueta, COUNT(r.id_reproduccion) as valor
            FROM REPRODUCCIONES r
            JOIN CONTENIDO c ON r.id_contenido = c.id_contenido
            JOIN CATEGORIAS cat ON c.id_categoria = cat.id_categoria
            WHERE r.fecha_hora_inicio >= TO_DATE(:1, 'YYYY-MM-DD') AND r.fecha_hora_inicio <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY cat.nombre ORDER BY valor DESC
        """,
        "genero": """
            SELECT g.nombre as etiqueta, COUNT(r.id_reproduccion) as valor
            FROM REPRODUCCIONES r
            JOIN CONTENIDO_GENERO cg ON r.id_contenido = cg.id_contenido
            JOIN GENEROS g ON cg.id_genero = g.id_genero
            WHERE r.fecha_hora_inicio >= TO_DATE(:1, 'YYYY-MM-DD') AND r.fecha_hora_inicio <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY g.nombre ORDER BY valor DESC
        """,
        "dispositivo": """
            SELECT 
                CASE 
                    WHEN UPPER(dispositivo) LIKE '%TV%' THEN 'Televisor (Smart TV)'
                    WHEN UPPER(dispositivo) LIKE '%MÓVIL%' OR UPPER(dispositivo) LIKE '%MOVIL%' OR UPPER(dispositivo) LIKE '%CELULAR%' THEN 'Dispositivo Móvil'
                    WHEN UPPER(dispositivo) LIKE '%TABLET%' THEN 'Tablet'
                    ELSE dispositivo 
                END as etiqueta, 
                COUNT(id_reproduccion) as valor
            FROM REPRODUCCIONES
            WHERE fecha_hora_inicio >= TO_DATE(:1, 'YYYY-MM-DD') AND fecha_hora_inicio <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY 
                CASE 
                    WHEN UPPER(dispositivo) LIKE '%TV%' THEN 'Televisor (Smart TV)'
                    WHEN UPPER(dispositivo) LIKE '%MÓVIL%' OR UPPER(dispositivo) LIKE '%MOVIL%' OR UPPER(dispositivo) LIKE '%CELULAR%' THEN 'Dispositivo Móvil'
                    WHEN UPPER(dispositivo) LIKE '%TABLET%' THEN 'Tablet'
                    ELSE dispositivo 
                END
            ORDER BY valor DESC
        """,
        "plan": """
            SELECT pl.nombre as etiqueta, COUNT(r.id_reproduccion) as valor
            FROM REPRODUCCIONES r
            JOIN PERFILES p ON r.id_perfil = p.id_perfil
            JOIN USUARIOS u ON p.id_usuario = u.id_usuario
            JOIN PLANES pl ON u.id_plan = pl.id_plan
            GROUP BY pl.nombre ORDER BY valor DESC
        """,
        "periodo": """
            SELECT TO_CHAR(TRUNC(fecha_hora_inicio, 'MM'), 'YYYY-MM') as etiqueta, COUNT(id_reproduccion) as valor
            FROM REPRODUCCIONES
            WHERE fecha_hora_inicio >= TO_DATE(:1, 'YYYY-MM-DD') 
              AND fecha_hora_inicio <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY TRUNC(fecha_hora_inicio, 'MM')
            ORDER BY etiqueta
        """
    }

    if tipo not in queries:
        return {"status": "error", "mensaje": "Tipo de reporte de consumo no válido"}

    try:
        cursor = conn.cursor()
        # El tipo 'plan' no usa filtros de fecha en su SQL actual, los demás sí.
        if tipo == 'plan':
            cursor.execute(queries[tipo])
        else:
            cursor.execute(queries[tipo], [fecha_inicio, fecha_fin])
            
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        if conn: conn.close()
        print(f"Error en reporte de consumo ({tipo}): {str(e)}")
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/finanzas")
def obtener_reporte_finanzas(
    tipo: str, 
    fecha_inicio: str = '2024-01-01', 
    fecha_fin: str = '2026-12-31',
    authorization: str = Header(default=None)
):
    """Reportes financieros: ciudad, plan."""
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}

    queries = {
        "ciudad": """
            SELECT u.ciudad_residencia as etiqueta, SUM(p.monto) as valor
            FROM PAGOS p
            JOIN USUARIOS u ON p.id_usuario = u.id_usuario
            WHERE p.estado_pago = 'EXITOSO'
              AND p.fecha >= TO_DATE(:1, 'YYYY-MM-DD') AND p.fecha <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY u.ciudad_residencia ORDER BY valor DESC
        """,
        "plan": """
            SELECT pl.nombre as etiqueta, SUM(pa.monto) as valor
            FROM PAGOS pa
            JOIN USUARIOS u ON pa.id_usuario = u.id_usuario
            JOIN PLANES pl ON u.id_plan = pl.id_plan
            WHERE pa.estado_pago = 'EXITOSO'
              AND pa.fecha >= TO_DATE(:1, 'YYYY-MM-DD') AND pa.fecha <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY pl.nombre ORDER BY valor DESC
        """,
        "periodo": """
            SELECT TO_CHAR(TRUNC(fecha, 'MM'), 'YYYY-MM') as etiqueta, SUM(monto) as valor
            FROM PAGOS
            WHERE estado_pago = 'EXITOSO'
              AND fecha >= TO_DATE(:1, 'YYYY-MM-DD') AND fecha <= TO_DATE(:2, 'YYYY-MM-DD') + 1
            GROUP BY TRUNC(fecha, 'MM')
            ORDER BY etiqueta
        """
    }

    if tipo not in queries:
        return {"status": "error", "mensaje": "Tipo de reporte financiero no válido"}

    try:
        cursor = conn.cursor()
        cursor.execute(queries[tipo], [fecha_inicio, fecha_fin])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/rendimiento-equipo")
def obtener_reporte_rendimiento(tipo: str, authorization: str = Header(default=None)):
    """Reportes de rendimiento: publicaciones, moderacion."""
    session = require_session(authorization)
    require_modulo(session, "reportes")
    conn = get_session_connection(session)
    if not conn: return {"status": "error", "mensaje": "Sin conexión"}

    queries = {
        "publicaciones": """
            SELECT e.nombre as etiqueta, COUNT(c.id_contenido) as valor
            FROM EMPLEADOS e
            LEFT JOIN CONTENIDO c ON e.id_empleado = c.id_empleado_resp
            GROUP BY e.nombre ORDER BY valor DESC
        """,
        "moderacion": """
            SELECT e.nombre as etiqueta, COUNT(r.id_reporte) as valor
            FROM EMPLEADOS e
            LEFT JOIN REPORTES r ON e.id_empleado = r.id_moderador
            WHERE r.estado = 'RESUELTO' OR r.id_reporte IS NULL
            GROUP BY e.nombre ORDER BY valor DESC
        """
    }

    if tipo not in queries:
        return {"status": "error", "mensaje": "Tipo de reporte de rendimiento no válido"}

    try:
        cursor = conn.cursor()
        cursor.execute(queries[tipo])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/reportes/usuarios-vencidos")
def obtener_usuarios_vencidos(authorization: str = Header(default=None)):
    """
    Reporte de usuarios con suscripción vencida (>30 días sin pago).
    Incluye: Nombre, Email, Plan, Días de Mora y Monto Adeudado.
    """
    session = require_session(authorization)
    require_modulo(session, "reportes")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        # Lógica: Más de 30 días o Estado INACTIVO.
        # Monto = Meses de mora * Precio mensual del plan.
        sql = """
            SELECT 
                u.nombre, 
                u.email, 
                pl.nombre as plan, 
                COALESCE(ROUND(SYSDATE - u.fecha_ultimo_pago), 0) as dias_mora,
                COALESCE(GREATEST(1, FLOOR((SYSDATE - u.fecha_ultimo_pago) / 30)), 1) * pl.precio_mensual as monto_adeudado
            FROM USUARIOS u
            JOIN PLANES pl ON u.id_plan = pl.id_plan
            WHERE (SYSDATE - u.fecha_ultimo_pago) > 30 
               OR u.estado_cuenta = 'INACTIVO'
               OR u.fecha_ultimo_pago IS NULL
            ORDER BY dias_mora DESC
        """
        cursor.execute(sql)
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        if conn: conn.close()
        return {"status": "error", "mensaje": str(e)}


# ============================================================
# MÓDULO: CAMBIAR PLAN (SOPORTE, ADMIN)
# ============================================================

class CambiarPlanRequest(BaseModel):
    id_usuario: int
    id_nuevo_plan: int


@app.get("/api/soporte/buscar-usuario")
def buscar_usuario(email: str = "", authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "cambiar-plan")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        sql = """
            SELECT u.id_usuario, u.nombre, u.email, u.estado_cuenta,
                   p.nombre AS nombre_plan, p.id_plan
            FROM USUARIOS u
            JOIN PLANES p ON u.id_plan = p.id_plan
            WHERE UPPER(u.email) LIKE UPPER(:1)
            ORDER BY u.id_usuario
            FETCH FIRST 10 ROWS ONLY
        """
        cursor.execute(sql, [f'%{email}%'])
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/soporte/planes")
def listar_planes(authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "cambiar-plan")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT id_plan, nombre, precio_mensual, num_pantallas FROM PLANES ORDER BY id_plan")
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.post("/api/soporte/cambiar-plan")
def cambiar_plan(req: CambiarPlanRequest, authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "cambiar-plan")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        cursor.callproc("SP_CAMBIAR_PLAN", [req.id_usuario, req.id_nuevo_plan])
        cursor.close()
        conn.close()
        return {"status": "success", "mensaje": "¡Plan actualizado!"}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


# ============================================================
# MÓDULO: CATÁLOGO DE CONTENIDO (CONTENIDO, ADMIN)
# ============================================================

@app.get("/api/catalogo/contenido")
def listar_contenido(id_perfil: Optional[int] = None, authorization: str = Header(default=None)):
    """Lista todo el catálogo de contenido filtrado por perfil (Kid friendly logic)."""
    session = require_session(authorization)
    require_modulo(session, "catalogo")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        
        # Filtro de Clasificación Edad si es un perfil infantil
        filtro_edad = ""
        if id_perfil is not None:
            # Obtener tipo de perfil
            cursor.execute("SELECT tipo FROM PERFILES WHERE id_perfil = :1", [id_perfil])
            res = cursor.fetchone()
            if res and res[0] == 'INFANTIL':
                filtro_edad = "AND c.clasificacion_edad IN ('TP', '+7', '+13')"

        sql = f"""
            SELECT c.id_contenido, c.titulo, c.anio_lanzamiento, c.duracion,
                   c.clasificacion_edad, c.es_original, c.popularidad,
                   cat.nombre AS categoria
            FROM CONTENIDO c
            JOIN CATEGORIAS cat ON c.id_categoria = cat.id_categoria
            WHERE 1=1 {filtro_edad}
            ORDER BY c.popularidad DESC
            FETCH FIRST 50 ROWS ONLY
        """
        cursor.execute(sql)
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}


@app.get("/api/catalogo/estadisticas")
def estadisticas_contenido(authorization: str = Header(default=None)):
    session = require_session(authorization)
    require_modulo(session, "catalogo")

    conn = get_session_connection(session)
    if not conn:
        return {"status": "error", "mensaje": "Sin conexión a Oracle"}
    try:
        cursor = conn.cursor()
        sql = """
            SELECT c.titulo,
                   COUNT(r.id_reproduccion) AS total_reproducciones,
                   ROUND(AVG(cal.estrellas), 1) AS promedio_estrellas
            FROM CONTENIDO c
            LEFT JOIN REPRODUCCIONES r ON c.id_contenido = r.id_contenido
            LEFT JOIN CALIFICACIONES cal ON c.id_contenido = cal.id_contenido
            GROUP BY c.titulo
            ORDER BY total_reproducciones DESC
            FETCH FIRST 20 ROWS ONLY
        """
        cursor.execute(sql)
        cols = [col[0] for col in cursor.description]
        rows = cursor.fetchall()
        datos = [dict(zip(cols, row)) for row in rows]
        cursor.close()
        conn.close()
        return {"status": "success", "data": datos}
    except Exception as e:
        return {"status": "error", "mensaje": str(e)}
