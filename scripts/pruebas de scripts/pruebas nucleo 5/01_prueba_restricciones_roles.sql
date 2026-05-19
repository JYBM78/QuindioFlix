-- =======================================================================
-- NÚCLEO 5: PRUEBA DE RESTRICCIONES DE ROLES Y PROFILE
-- =======================================================================
-- RESULTADO: c) Demostrar que cada usuario solo puede hacer lo permitido.
-- =======================================================================

/*
INSTRUCCIONES PARA EL CERTIFICADOR / PROFESOR:
Dado que la seguridad en Oracle se evalúa estrictamente por "Sesión Lógica",
debes crear en SQL Developer nuevas conexiones utilizando el nombre de usuario
creado en el nucleo anterior. Luego, utiliza los comandos presentados abajo
en sus respectivas ventanas para tomar las CAPTURAS DE PANTALLA EXIGIDAS.
*/

PROMPT >> ==============================================================
PROMPT >> ESCENARIO 1: PRUEBA DE PROFILE (ATAQUE DE FUERZA BRUTA)
PROMPT >> ==============================================================
-- 1. Intentar iniciar conexión con el usuario USER_SOPORTE en SQL Developer.
-- 2. Al pedir clave, ingresar un texto incorrecto a propósito (TRES VECES).
-- 3. RESULTADO ESPERADO FOTOGRÁFICO:
-- Al 4to intento exacto obtendrás un rechazo sistémico:
-- "ORA-28000: the account is locked" (Perfil Exitoso).


PROMPT >> ==============================================================
PROMPT >> ESCENARIO 2: USUARIO DE CONTENIDO METIÉNDOSE CON USUARIOS
PROMPT >> ==============================================================
-- 1. En tu Conexión con USER_CONTENIDO (Clave: QuindioCont123), corre lo legal:
-- SELECT * FROM CALIFICACIONES; -- (Dará resultado satisfactorio y leerá las calificaciones).

-- 2. Acto seguido intenta una operación ILEGAL:
-- DELETE FROM USUARIOS WHERE id_usuario = 1;

-- 3. RESULTADO ESPERADO FOTOGRÁFICO:
-- "ORA-01031: insuficientes privilegios" (Mínimo Privilegio Exitoso).


PROMPT >> ==============================================================
PROMPT >> ESCENARIO 3: USUARIO ANALISTA INTENTANDO CAMBIAR FACTURACIÓN
PROMPT >> ==============================================================
-- 1. En la Conexión de USER_ANALISTA (Clave: QuindioAnalis123), saca tu reporte (legal):
-- SELECT * FROM PAGOS; 

-- 2. Intenta manipular las finanzas de la empresa sin autorización (Ilegal):
-- UPDATE PAGOS SET monto = 0 WHERE id_pago = 100;

-- 3. RESULTADO ESPERADO FOTOGRÁFICO:
-- "ORA-01031: insuficientes privilegios"


PROMPT >> ==============================================================
PROMPT >> ESCENARIO 4: SOPORTE INTENTANDO VER NÓMINA EMPLEADOS OCULTA
PROMPT >> ==============================================================
-- 1. En la Conexión de USER_SOPORTE, dar soporte cambiando un plan (legal):
-- EXEC SP_CAMBIAR_PLAN(p_id_usuario => 1, p_id_nuevo_plan => 2); 

-- 2. Tratar de ver las tablas restringidas que no se asignaron en su ROL (Ilegal):
-- SELECT * FROM EMPLEADOS;

-- 3. RESULTADO ESPERADO FOTOGRÁFICO:
-- "ORA-00942: la tabla o vista no existe" 
-- Encriptación y ofuscación (Masking). Ante los ojos del rol de soporte,
-- esa tabla literalmente ni siquiera existe en el sistema.
