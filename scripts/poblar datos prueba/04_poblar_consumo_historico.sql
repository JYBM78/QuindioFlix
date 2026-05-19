-- ==============================================================================
-- Script 4: Poblamiento de Consumo Histórico (2024-2025)
-- Objetivo: Generar una curva de aprendizaje y consumo realista para QuindioFlix
--           inyectando reproducciones en TODOS los meses desde Enero 2024.
-- ==============================================================================

DECLARE
    v_fecha DATE;
    v_reps_por_mes CONSTANT NUMBER := 15; -- 15 reproducciones por mes para que se vea nutrida
BEGIN
    -- Borramos reproducciones previas si se desea limpiar (Opcional, aquí solo sumamos)
    -- DELETE FROM REPRODUCCIONES WHERE fecha_hora_inicio < TRUNC(SYSDATE, 'YYYY');

    FOR anio IN 2024..2025 LOOP
        FOR mes IN 1..12 LOOP
            -- No poblamos meses del futuro (2025 mas adelante del actual si aplica)
            -- Pero para fines de analítica y pruebas gerenciales, poblaremos todo.
            
            v_fecha := TO_DATE(anio || '-' || mes || '-15', 'YYYY-MM-DD');
            
            FOR r IN 1..v_reps_por_mes LOOP
                INSERT INTO REPRODUCCIONES (
                    id_reproduccion, 
                    id_perfil, 
                    id_contenido, 
                    fecha_hora_inicio, 
                    dispositivo, 
                    porcentaje_avance
                )
                VALUES (
                    SEQ_REPRODUCCIONES.NEXTVAL,
                    MOD(r, 50) + 5000, -- Rotamos entre los primeros 50 perfiles de prueba
                    MOD(r, 10) + 1,    -- Rotamos entre los 10 contenidos disponibles
                    v_fecha + (r * 0.1), -- Espaciamos un poco las fechas dentro del mes
                    CASE MOD(r, 4)
                        WHEN 0 THEN 'Smart TV'
                        WHEN 1 THEN 'Movil'
                        WHEN 2 THEN 'Tablet'
                        WHEN 3 THEN 'Celular'
                    END,
                    MOD(r * 10, 100)
                );
            END LOOP;
        END LOOP;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Poblamiento histórico (2024-2025) completado exitosamente.');
END;
/
