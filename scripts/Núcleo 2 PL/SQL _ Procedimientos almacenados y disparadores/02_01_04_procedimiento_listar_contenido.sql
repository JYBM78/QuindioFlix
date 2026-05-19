REM 02_01_04: SP_LISTAR_CONTENIDO_SEGURO (FILTRADO POR PERFIL)
CREATE OR REPLACE PROCEDURE SP_LISTAR_CONTENIDO_SEGURO(
    p_id_perfil IN NUMBER
) AS
    v_tipo_perfil VARCHAR2(20);
    CURSOR c_contenido IS 
        SELECT id_contenido, titulo, clasificacion_edad 
        FROM CONTENIDO
        WHERE (v_tipo_perfil = 'ADULTO') 
           OR (v_tipo_perfil = 'INFANTIL' AND clasificacion_edad IN ('TP', '+7', '+13'))
        ORDER BY titulo;
BEGIN
    -- 1. Identificar tipo de perfil
    SELECT tipo INTO v_tipo_perfil FROM PERFILES WHERE id_perfil = p_id_perfil;
    
    DBMS_OUTPUT.PUT_LINE('Listando contenido apto para perfil: ' || v_tipo_perfil);
    DBMS_OUTPUT.PUT_LINE('-------------------------------------------');
    
    -- 2. Recorrer y mostrar
    FOR r IN c_contenido LOOP
        DBMS_OUTPUT.PUT_LINE(r.id_contenido || ' | ' || RPAD(r.titulo, 30) || ' | ' || r.clasificacion_edad);
    END LOOP;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Perfil no encontrado.');
END;
/
