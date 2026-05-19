SET SERVEROUTPUT ON;
SET VERIFY OFF;

PROMPT >> PRUEBA INTERACTIVA DEL CURSOR: SP_ACTUALIZAR_POPULARIDAD
PROMPT >> Este script consultara la popularidad de un contenido.
PROMPT >> Le inyectara 5 reproducciones ficticias completas (100% de avance).
PROMPT >> Ejecutara el cursor oficial, mostrándote cómo la popularidad subió.
PROMPT >> Ingrese un ID de Contenido (Pelicula/Serie) para la prueba (Ej: 1):
ACCEPT v_id_cont NUMBER PROMPT 'ID Contenido: '

DECLARE
    v_id_contenido NUMBER := &v_id_cont;
    v_pop_antes NUMBER;
    v_pop_despues NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    
    -- 1. Consultamos la popularidad original
    BEGIN
        SELECT popularidad INTO v_pop_antes
        FROM CONTENIDO WHERE id_contenido = v_id_contenido;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Contenido no encontrado. Terminando prueba.');
            RETURN;
    END;
    
    DBMS_OUTPUT.PUT_LINE('Paso 1: La popularidad original en Base de Datos del contenido ' || v_id_contenido || ' es: ' || v_pop_antes);
    
    -- 2. Inyectamos 5 reproducciones exitosas (100% avance) garantizadas para no chocar lógicas
    FOR i IN 1..5 LOOP
        INSERT INTO REPRODUCCIONES (id_reproduccion, id_perfil, id_contenido, dispositivo, porcentaje_avance)
        VALUES (SEQ_REPRODUCCIONES.NEXTVAL, 1, v_id_contenido, 'TV_Test_Virtual', 100);
    END LOOP;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Paso 2: Se inyectaron 5 nuevas reproducciones al 100% de éxito como prueba.');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 3: LLAMANDO AL PROCEDIMIENTO QUE CONTIENE EL CURSOR...');
    DBMS_OUTPUT.PUT_LINE('');
    
    -- 3. Llamamos el cursor oficial que barre la tabla y actualiza popularidad con p>=90%
    SP_ACTUALIZAR_POPULARIDAD;
    
    -- 4. Verificamos el resultado post-cursor
    SELECT popularidad INTO v_pop_despues
    FROM CONTENIDO WHERE id_contenido = v_id_contenido;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Paso 4: RESULTADO DEL CURSOR AUTOMATICO');
    DBMS_OUTPUT.PUT_LINE('La popularidad final oficial ahora es de: ' || v_pop_despues);
    DBMS_OUTPUT.PUT_LINE('--- Se evidencia que el cursor barrio la BD y le asigno nuevas sumatorias ---');
    
    -- 5. Eliminamos la "basura" de prueba de la BD para dejarla limpia
    DELETE FROM REPRODUCCIONES WHERE dispositivo = 'TV_Test_Virtual' AND id_contenido = v_id_contenido;
    UPDATE CONTENIDO SET popularidad = v_pop_antes WHERE id_contenido = v_id_contenido;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('(Borrando bots de prueba... Sistema devuelto a su normalidad).');
    DBMS_OUTPUT.PUT_LINE('>> PRUEBA DEL CURSOR FINALIZADA.');
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/
SET VERIFY ON;
