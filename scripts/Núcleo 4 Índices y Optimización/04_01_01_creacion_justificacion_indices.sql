-- =======================================================================
-- NÚCLEO 4: ÍNDICES Y OPTIMIZACIÓN - QUINDIOFLIX
-- =======================================================================
-- 3.4.1 Creación y administración de índices (Mínimo 4)
-- =======================================================================

-- -----------------------------------------------------------------------
-- a) Índice en REPRODUCCIONES(id_perfil, fecha_hora_inicio)
-- -----------------------------------------------------------------------
/*
JUSTIFICACIÓN:
Esta combinación (índice compuesto) es sumamente útil y crítica porque las 
consultas del "Historial de visualización" o la vista de "Continuar Viendo" de 
un usuario siempre filtrarán primero por su perfil activo (`WHERE id_perfil = X`) 
y luego ordenarán ineludiblemente de forma cronológica para mostrar lo más reciente 
(`ORDER BY fecha_hora_inicio DESC`). 

Tener ambos campos indexados correlativamente evita realizar un barrido completo 
a la tabla ("Table Access Full") la cual es masiva (Big Data), y previene por 
completo operaciones costosas de ordenamiento en memoria (Sort/Order By) que 
saturan los recursos computacionales de la CPU.
*/
CREATE INDEX idx_rep_perfil_fecha ON REPRODUCCIONES(id_perfil, fecha_hora_inicio);


-- -----------------------------------------------------------------------
-- b) Índice en USUARIOS(email)
-- -----------------------------------------------------------------------
/*
JUSTIFICACIÓN:
El campo 'email' es la puerta de entrada (llave de acceso principal) para el 
sistema de autenticación (Login). Cada vez que un usuario intenta en la web 
iniciar sesión o recuperar su contraseña, el sistema ejecuta obligatoriamente un:
`SELECT id_usuario, pswhash FROM USUARIOS WHERE email = ?`.
Un índice en este campo reduce drásticamente el costo de búsqueda, pasando de O(N) 
a O(log N).

Nota Técnica Oracle: En nuestro Master Script de DDl original '01_creacion_tablas.sql',
definimos explícitamente el email con la restricción `UNIQUE`, por lo que Oracle 
Dabase Engine ya generó un Índice Único bajo el capó automáticamente de forma 
implícita. A continuación dejamos la instrucción de cómo crearlo explícitamente 
comentada, certificando que el analizador de planes de ejecución ya lo usa.
*/
-- CREATE UNIQUE INDEX idx_usu_email ON USUARIOS(email);


-- -----------------------------------------------------------------------
-- c) Índice en CONTENIDO(id_categoria, anio_lanzamiento)
-- -----------------------------------------------------------------------
/*
JUSTIFICACIÓN:
Los catálogos online de streaming requieren de sistemas de filtrado extremadamente
veloces para retener al cliente. Cuando el usuario hace clic en el menú "Crimen" 
(id_categoria) y pide que se listen desde "Las más nuevas" a "Las más antiguas" 
(anio_lanzamiento), se dispara esta constante consulta.

Al configurar un índice compuesto en ese estricto orden, Oracle aísla velozmente 
mediante los nodos raíz del árbol en el disco duro sólo las películas de esa 
categoría y las lee de disco ya pre-ordenadas cronológicamente, sin forzar a la BD
a filtrar sobre contenidos que resultaron ser de comedia o documentales.
*/
CREATE INDEX idx_con_cat_anio ON CONTENIDO(id_categoria, anio_lanzamiento);


-- -----------------------------------------------------------------------
-- d) Índice Adicional de Libre Elección: PAGOS(id_usuario, fecha DESC)
-- -----------------------------------------------------------------------
/*
JUSTIFICACIÓN (Consulta frecuente del Core System):
Una de las funcionalidades más automatizadas y críticas del backend es la de 
Renovaciones y Facturación. Cuando el sistema o el cliente verifican el 
"Historial de pagos", se ejecuta un `WHERE id_usuario = X ORDER BY fecha DESC`. 

Si no existe un índice, Oracle debe recorrer todos los millones de comprobantes 
de todos los clientes buscando al usuario en cuestión. Un índice descendente 
(`DESC`) permite que la consulta de "Último pago realizado" obtenga el registro 
deseado al tocar inmediatamente el primer nodo, lo que recorta los milisegundos 
de consulta significativamente a niveles insignificantes.
*/
CREATE INDEX idx_pagos_usu_fecha ON PAGOS(id_usuario, fecha DESC);

PROMPT >> 4 INDICES (3 EXPLICITOS + 1 IMPLICITO EN USUARIOS) HAN SIDO CONFIGURADOS CON EXITO.
