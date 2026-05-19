-- ==============================================================================
-- Script 2: Poblar Perfiles y Reproducciones
-- Objetivo: Generar perfiles y simulaciones de contenido visto (reproducciones)
--           asociado a los usuarios recién creados. Requerido para gráficas Top.
-- ==============================================================================

BEGIN
    FOR i IN 2000..2049 LOOP
        
        -- 1. Intentar crear el perfil (Tolerancia a fallas mediante bloque)
        BEGIN
            INSERT INTO PERFILES (id_perfil, id_usuario, nombre, avatar, tipo)
            VALUES (i + 3000, i, 'Perfil ' || i, 'avatar.png', 'ADULTO');
        EXCEPTION WHEN OTHERS THEN NULL; 
        END;

        -- 2. ASIGNAR REPRODUCCIONES
        -- Aseguramos que solo vea contenido que sí existe (ID 1 o 2). IDs autogenerados.
        
        -- Primera visualización
        INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
        VALUES (
            SEQ_REPRODUCCIONES.NEXTVAL, 
            i + 3000, 
            MOD(i, 2) + 1,       -- Genera Película 1 o 2
            SYSDATE - MOD(i, 30), 
            'Smart TV', 
            100
        );
        
        -- Segunda visualización
        INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, fecha_hora_inicio, dispositivo, porcentaje_avance)
        VALUES (
            SEQ_REPRODUCCIONES.NEXTVAL, 
            i + 3000, 
            MOD(i+1, 2) + 1,     -- La película alterna a la elegida arriba
            SYSDATE - MOD(i, 15), 
            'Móvil', 
            50
        );

    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Historial de perfiles y reproducciones poblado con éxito.');
END;
/
