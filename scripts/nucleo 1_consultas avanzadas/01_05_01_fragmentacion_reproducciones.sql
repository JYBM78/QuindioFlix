REM 03_05_01: FRAGMENTACION DE TABLA REPRODUCCIONES (PARTICIONAMIENTO)
SET FEEDBACK OFF;

PROMPT >> Iniciando proceso de fragmentacion...

/* 
JUSTIFICACION:
Se ha decidido fragmentar (particionar) la tabla REPRODUCCIONES por RANGO DE FECHAS (Range Partitioning)
debido a que es la tabla con mayor volumen de crecimiento en QuindioFlix. 
Esto permite:
1. Mejora en el rendimiento: Las consultas filtradas por anio solo escanean la particion relevante (Partition Pruning).
2. Facilidad de mantenimiento: Es posible archivar o borrar un anio completo (drop partition) sin afectar el resto.
3. Desempeno de E/S: Al usar Tablespaces diferentes, los datos podrian residir en discos fisicos distintos.
*/

-- NOTA: La creacion de Tablespaces requiere permisos de SYSDBA. 
-- Si estas en un entorno restringido, usa tablespaces existentes.

PROMPT >> 1. Recreando la tabla con particionamiento por rango...

-- Eliminamos la version no particionada
DROP TABLE REPRODUCCIONES CASCADE CONSTRAINTS;

CREATE TABLE REPRODUCCIONES (
    id_reproduccion NUMBER PRIMARY KEY,
    id_perfil NUMBER NOT NULL,
    id_contenido NUMBER NOT NULL,
    id_episodio NUMBER,
    fecha_hora_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_hora_fin TIMESTAMP,
    dispositivo VARCHAR2(50),
    porcentaje_avance NUMBER(3) DEFAULT 0,
    CONSTRAINT fk_rep_per_p FOREIGN KEY (id_perfil) REFERENCES PERFILES(id_perfil),
    CONSTRAINT fk_rep_con_p FOREIGN KEY (id_contenido) REFERENCES CONTENIDO(id_contenido),
    CONSTRAINT fk_rep_epi_p FOREIGN KEY (id_episodio) REFERENCES EPISODIOS(id_episodio)
)
PARTITION BY RANGE (fecha_hora_inicio) (
    PARTITION p_2024 VALUES LESS THAN (TO_TIMESTAMP('2025-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS')),
    PARTITION p_2025 VALUES LESS THAN (TO_TIMESTAMP('2026-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS')),
    PARTITION p_futuro VALUES LESS THAN (MAXVALUE)
);

PROMPT >> 2. Insertando datos de prueba para verificar particiones...

INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo)
VALUES (9001, 1, 1, TO_TIMESTAMP('2024-06-15 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'TV');

INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo)
VALUES (9002, 1, 1, TO_TIMESTAMP('2025-02-10 20:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Celular');

PROMPT >> 3. Refrescando estadisticas para ver el conteo...
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'REPRODUCCIONES');

PROMPT >> 4. Verificando distribucion fisica de los datos...
COLUMN partition_name FORMAT A15;
COLUMN high_value FORMAT A35;

SELECT partition_name, high_value, num_rows 
FROM user_tab_partitions 
WHERE table_name = 'REPRODUCCIONES';

PROMPT >> 5. Consulta Interactiva por Particion:
PROMPT >> Escriba el nombre de la particion a consultar (Ej: p_2024 o p_2025)
SELECT id_reproduccion, fecha_hora_inicio, dispositivo 
FROM REPRODUCCIONES PARTITION (&nombre_particion);

PROMPT >> TABLA REPRODUCCIONES FRAGMENTADA EXITOSAMENTE.
SET FEEDBACK ON;
