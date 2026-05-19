REM 02_04_02: CURSOR - ACTUALIZAR POPULARIDAD DE CONTENIDO
CREATE OR REPLACE PROCEDURE SP_ACTUALIZAR_POPULARIDAD AS
    CURSOR cur_popularidad IS
        SELECT id_contenido, COUNT(*) as conteo
        FROM REPRODUCCIONES
        WHERE porcentaje_avance >= 90
        GROUP BY id_contenido;
BEGIN
    FOR rec IN cur_popularidad LOOP
        UPDATE CONTENIDO SET popularidad = rec.conteo WHERE id_contenido = rec.id_contenido;
    END LOOP;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Popularidad actualizada basada en reproducciones completas.');
END;
/
