-- ==============================================================================
-- Script 1: Poblar Usuarios y Pagos
-- Objetivo: Poblar masivamente la tabla de USUARIOS con diversas ciudades
--           y la tabla PAGOS para el análisis financiero.
-- ==============================================================================

BEGIN
    FOR i IN 2000..2049 LOOP
        
        -- 1. INSERTAR USUARIO (IDs desde el 2000 al 2049)
        INSERT INTO USUARIOS (id_usuario, nombre, email, telefono, fecha_nacimiento, ciudad_residencia, id_plan)
        VALUES (
            i, 
            'Usuario Region ' || i, 
            'correociudad' || i || '@test.com', -- Correo completamente único
            '3330' || i,                      -- Teléfono completamente único
            DATE '1990-01-01' + i, 
            CASE MOD(i, 8) 
                WHEN 0 THEN 'Bogotá' 
                WHEN 1 THEN 'Medellín' 
                WHEN 2 THEN 'Cali' 
                WHEN 3 THEN 'Barranquilla' 
                WHEN 4 THEN 'Cartagena' 
                WHEN 5 THEN 'Manizales' 
                WHEN 6 THEN 'Santa Marta' 
                ELSE 'Bucaramanga' 
            END, 
            MOD(i,3)+1
        );

        -- 2. INSERTAR PAGO ASOCIADO (para que aparezcan inmediatamente en el reporte Financiero)
        INSERT INTO PAGOS (id_pago, id_usuario, monto, metodo_pago, estado_pago)
        VALUES (
            i + 5000, -- id_pago único del 7000 en adelante
            i, 
            CASE MOD(i,3)+1
                WHEN 1 THEN 14900
                WHEN 2 THEN 24900
                WHEN 3 THEN 34900
            END,
            CASE MOD(i, 2)
                WHEN 0 THEN 'T. Crédito'
                ELSE 'PSE'
            END, 
            'EXITOSO'
        );
        
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Nuevos usuarios y pagos generados exitosamente.');
END;
/
