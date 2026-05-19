import oracledb
import os
from dotenv import load_dotenv

# Cargar variables del entorno desde el archivo .env
load_dotenv()

# Parámetros de conexión a Oracle (usuario por defecto del .env)
DB_USER = os.getenv("DB_USER", "USER_ADMIN")
DB_PASSWORD = os.getenv("DB_PASSWORD", "QuindioAdmin123")
DB_DSN = os.getenv("DB_DSN", "localhost:1521/XE") 

def get_connection():
    """
    Establece y devuelve una única conexión hacia Oracle Database
    usando las credenciales por defecto del archivo .env.
    Recuerda cerrar la conexión en los endpoints donde la llames.
    """
    try:
        connection = oracledb.connect(
            user=DB_USER,
            password=DB_PASSWORD,
            dsn=DB_DSN
        )
        return connection
    except oracledb.Error as e:
        error_obj, = e.args
        print(f"Error crítico conectando a la BD: Código {error_obj.code} - {error_obj.message}")
        return None
    except Exception as general_error:
        print(f"Error inesperado: {general_error}")
        return None


def get_connection_for_user(username: str, password: str):
    """
    Crea una conexión a Oracle con credenciales dinámicas (para login por roles).
    Retorna (connection, None) si es exitosa, o (None, mensaje_error) si falla.
    """
    try:
        connection = oracledb.connect(
            user=username,
            password=password,
            dsn=DB_DSN
        )
        return connection, None
    except oracledb.Error as e:
        error_obj, = e.args
        error_msg = error_obj.message
        # Mensajes amigables según el código ORA
        if error_obj.code == 1017:
            error_msg = "Usuario o contraseña incorrectos."
        elif error_obj.code == 28000:
            error_msg = "La cuenta está bloqueada. Contacte al administrador."
        elif error_obj.code == 28001:
            error_msg = "La contraseña ha expirado."
        elif error_obj.code == 12541:
            error_msg = "No se puede conectar al Listener de Oracle. ¿Está encendido?"
        return None, error_msg
    except Exception as general_error:
        return None, str(general_error)


def get_user_roles(connection) -> list:
    """
    Consulta los roles asignados al usuario de la conexión actual.
    Retorna una lista de nombres de rol, e.g. ['ROL_ADMIN'].
    """
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT GRANTED_ROLE FROM USER_ROLE_PRIVS")
        roles = [row[0] for row in cursor.fetchall()]
        cursor.close()
        return roles
    except Exception:
        return []
