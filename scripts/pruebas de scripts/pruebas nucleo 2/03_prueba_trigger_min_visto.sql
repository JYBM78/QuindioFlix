SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DEL TRIGGER: TRG_VALIDAR_CALIF
PROMPT >> Este script verificara tu avance actual. Si es < 50%, comprobara el bloqueo y luego lo subira para dejarte calificar.
PROMPT >> Si tu avance ya es >= 50%, ejecutara la calificacion normalmente.
PROMPT >> Ingrese un ID de Perfil para la prueba (Ej: 1):
ACCEPT v_id_perf NUMBER PROMPT 'ID Perfil: '

PROMPT >> Ingrese un ID de Contenido (Pelicula/Serie) para calificar (Ej: 1 o 2):
ACCEPT v_id_cont NUMBER PROMPT 'ID Contenido: '

PROMPT >> Ingrese la cantidad de estrellas a calificar (Numero del 1 al 5):
ACCEPT v_estrellas NUMBER PROMPT 'Estrellas: '

PROMPT >> Escriba una resenia para el contenido:
ACCEPT v_resenia CHAR PROMPT 'Resenia: '

DECLARE
    v_id_perfil NUMBER := &v_id_perf;
    v_id_contenido NUMBER := &v_id_cont;
    v_calif NUMBER := &v_estrellas;
    v_txt VARCHAR2(200) := '&v_resenia';
    v_visto NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    -- 1. Consultar el porcentaje actual (Manejando el caso donde ni siquiera haya empezado a verla)
    BEGIN
        SELECT MAX(porcentaje_avance) INTO v_visto
        FROM REPRODUCCIONES
        WHERE id_perfil = v_id_perfil AND id_contenido = v_id_contenido;
        
        IF v_visto IS NULL THEN
            v_visto := 0;
            -- La registramos desde cero para poder manipularla (0% avance inicial)
            INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, dispositivo, porcentaje_avance)
            VALUES (SEQ_REPRODUCCIONES.NEXTVAL, v_id_perfil, v_id_contenido, 'PC', v_visto);
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Paso 1: El perfil no tenia reproducciones. Se inicializo en 0%.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Paso 1: Porcentaje de avance actual detectado: ' || v_visto || '%');
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ocurrio un error al validar reproducciones: ' || SQLERRM);
            RETURN;
    END;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    -- 2. Validar qué camino tomar basados en el porcentaje actual
    IF v_visto >= 50 THEN
        DBMS_OUTPUT.PUT_LINE('Paso 2: Como ya vio mas del 50%, se procede a guardar tu calificacion NORMALMENTE...');
        BEGIN
            -- Limpiamos previas por si era un test repetido
            DELETE FROM CALIFICACIONES WHERE id_perfil = v_id_perfil AND id_contenido = v_id_contenido;
            
            INSERT INTO CALIFICACIONES (id_perfil, id_contenido, estrellas, resenia)
            VALUES (v_id_perfil, v_id_contenido, v_calif, v_txt);
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('>>> EXITO: CALIFICACION DE '|| v_calif ||' ESTRELLAS GUARDADA DIRECTAMENTE SIN BLOQUEOS <<<');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Error inesperado al calificar: ' || SQLERRM);
        END;
        
    ELSE
        -- Si es menor a 50%, probamos el bloqueo y luego arreglamos el porcentaje simulando que termino de verla
        DBMS_OUTPUT.PUT_LINE('Paso 2: Como vio menos del 50%, se intentara calificar ('|| v_calif ||' estrellas) para PROBAR QUE EL TRIGGER LA BLOQUEA...');
        BEGIN
            INSERT INTO CALIFICACIONES (id_perfil, id_contenido, estrellas, resenia)
            VALUES (v_id_perfil, v_id_contenido, v_calif, v_txt);
            
            DBMS_OUTPUT.PUT_LINE('ERROR: El trigger fallo. Dejo calificar sin haber visto el 50%.');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('>>> EL TRIGGER BLOQUEO CORRECTAMENTE TU CALIFICACION <<<');
                DBMS_OUTPUT.PUT_LINE('Mensaje arrojado por Oracle: ' || SQLERRM);
        END;
        
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('Paso 3: ACTUALIZANDO EL AVANCE AL 100% (Simulando que termino la pelicula)...');
        
        UPDATE REPRODUCCIONES SET porcentaje_avance = 100 
        WHERE id_perfil = v_id_perfil AND id_contenido = v_id_contenido;
        COMMIT;
        
        DBMS_OUTPUT.PUT_LINE('Paso 4: GUARDANDO TU CALIFICACION DE NUEVO (Ahora con 100% visto)...');
        BEGIN
            DELETE FROM CALIFICACIONES WHERE id_perfil = v_id_perfil AND id_contenido = v_id_contenido;
            INSERT INTO CALIFICACIONES (id_perfil, id_contenido, estrellas, resenia)
            VALUES (v_id_perfil, v_id_contenido, v_calif, v_txt);
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('>>> EXITO: CALIFICACION DE '|| v_calif ||' ESTRELLAS AHORA FUE PERMITIDA Y GUARDADA <<<');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Error en el re-intento al guardar la calificacion: ' || SQLERRM);
        END;
    END IF;

    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA INTERACTIVA FINALIZADA.');
END;
/

SET VERIFY ON
