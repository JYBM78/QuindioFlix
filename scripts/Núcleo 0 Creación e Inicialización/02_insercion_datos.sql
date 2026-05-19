-- SCRIPT DE INSERCIÓN DE DATOS - QUINDIOFLIX
-- VERSION UNIFICADA PARA 20 TABLAS

-- 1. PLANES
INSERT INTO PLANES VALUES (1, 'Básico', 14900, 1, 'SD', 2);
INSERT INTO PLANES VALUES (2, 'Estándar', 24900, 2, 'HD', 3);
INSERT INTO PLANES VALUES (3, 'Premium', 34900, 4, '4K', 5);

-- 2. CATEGORIAS
INSERT INTO CATEGORIAS VALUES (1, 'Película');
INSERT INTO CATEGORIAS VALUES (2, 'Serie');
INSERT INTO CATEGORIAS VALUES (3, 'Documental');
INSERT INTO CATEGORIAS VALUES (4, 'Música');
INSERT INTO CATEGORIAS VALUES (5, 'Podcast');

-- 3. GENEROS
INSERT INTO GENEROS VALUES (1, 'Acción');
INSERT INTO GENEROS VALUES (2, 'Comedia');
INSERT INTO GENEROS VALUES (3, 'Drama');
INSERT INTO GENEROS VALUES (4, 'Suspenso');

-- 4. DEPARTAMENTOS
INSERT INTO DEPARTAMENTOS VALUES (1, 'Contenido', NULL);
INSERT INTO DEPARTAMENTOS VALUES (2, 'Moderación', NULL);

-- 5. EMPLEADOS
INSERT INTO EMPLEADOS VALUES (1, 'Carlos Contenido', 1, NULL, 'Jefe Contenido');
INSERT INTO EMPLEADOS VALUES (2, 'María Moderación', 2, NULL, 'Moderador Senior');

UPDATE DEPARTAMENTOS SET id_jefe = 1 WHERE id_depto = 1;
UPDATE DEPARTAMENTOS SET id_jefe = 2 WHERE id_depto = 2;

-- 6. USUARIOS (Ejemplos iniciales)
INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan)
VALUES (1, 'Andrés Referidor', 'andres@example.com', '310123', DATE '1990-05-15', 'Armenia', 3);
INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan)
VALUES (2, 'Beatriz Referida', 'beatriz@example.com', '310456', DATE '1995-10-20', 'Pereira', 2);

-- Bucle para más usuarios
BEGIN
    FOR i IN 10..50 LOOP
        INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan)
        VALUES (i, 'Usuario ' || i, 'user' || i || '@test.com', '300' || i, DATE '1980-01-01' + i, 
                CASE MOD(i,3) WHEN 0 THEN 'Armenia' ELSE 'Pereira' END, MOD(i,3)+1);
    END LOOP;
END;
/

-- 7. REFERIDOS
INSERT INTO REFERIDOS (id_usuario_referidor, id_usuario_referido, beneficio_aplicado)
VALUES (1, 2, 'Y');

-- 8. PERFILES
INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
VALUES (1, 1, 'Andrés Principal', 'avatar1.png', 'ADULTO');
INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
VALUES (2, 1, 'Andrés Kids', 'kids.png', 'INFANTIL');
INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
VALUES (3, 2, 'Bea', 'avatar2.png', 'ADULTO');

-- 9. CONTENIDO
INSERT INTO CONTENIDO (id_contenido, titulo, anio_lanzamiento, duracion, sinopsis, clasificacion_edad, es_original, popularidad, id_categoria, id_empleado_resp)
VALUES (1, 'Pelicula Original QF', 2024, '110 min', 'Sinopsis...', '+16', 'Y', 10, 1, 1);
INSERT INTO CONTENIDO (id_contenido, titulo, anio_lanzamiento, duracion, sinopsis, clasificacion_edad, es_original, popularidad, id_categoria, id_empleado_resp)
VALUES (2, 'Serie Animada', 2023, '22 min', 'Niños...', 'TP', 'N', 15, 2, 1);
INSERT INTO CONTENIDO (id_contenido, titulo, anio_lanzamiento, duracion, sinopsis, clasificacion_edad, es_original, popularidad, id_categoria, id_empleado_resp)
VALUES (3, 'Película Adultos', 2024, '120 min', 'Solo adultos...', '+18', 'N', 5, 1, 1);

-- 9.5 CONTENIDO_GENERO (Se agregan los géneros para que los cruces funcionen)
INSERT INTO CONTENIDO_GENERO (id_contenido, id_genero) VALUES (1, 1);
INSERT INTO CONTENIDO_GENERO (id_contenido, id_genero) VALUES (2, 2);
INSERT INTO CONTENIDO_GENERO (id_contenido, id_genero) VALUES (3, 4);

-- Perfil adicional para el usuario 20 para pruebas interactiva
INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
VALUES (4, 20, 'Usuario 20 Principal', 'avatar20.png', 'ADULTO');

-- 10. REPRODUCCIONES
INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
VALUES (1, 1, 1, TIMESTAMP '2024-03-15 14:30:00', 'TV', 75);
INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
VALUES (2, 2, 2, TIMESTAMP '2024-08-20 10:00:00', 'Tablet', 100);
-- Reproducciones del usuario 20 en 2024 para pruebas del procedimiento reporte de consumo
INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
VALUES (3, 4, 1, TIMESTAMP '2024-05-10 20:00:00', 'TV', 100);
INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
VALUES (4, 4, 2, TIMESTAMP '2024-11-15 18:30:00', 'Movil', 50);

-- 11. PAGOS
INSERT INTO PAGOS (id_pago, id_usuario, monto, metodo_pago, estado_pago)
VALUES (1, 1, 34900, 'T. Crédito', 'EXITOSO');

-- 12. REPORTES
INSERT INTO REPORTES (id_reporte, id_perfil_reporta, id_contenido, id_moderador, descripcion, estado)
VALUES (1, 3, 1, 2, 'Lenguaje fuerte', 'PENDIENTE');

COMMIT;
PROMPT >> DATOS INSERTADOS CORRECTAMENTE.
