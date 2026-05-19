import oracledb
import os
from dotenv import load_dotenv

load_dotenv()
try:
    connection = oracledb.connect(
        user=os.getenv("DB_USER", "PABLO"),
        password=os.getenv("DB_PASSWORD", "Orcl1234"),
        dsn=os.getenv("DB_DSN", "localhost:1521/XE")
    )
    cursor = connection.cursor()
    cursor.execute("""
            SELECT 
                CASE 
                    WHEN UPPER(dispositivo) LIKE '%TV%' THEN 'Televisor (Smart TV)'
                    WHEN UPPER(dispositivo) LIKE '%MÓVIL%' OR UPPER(dispositivo) LIKE '%MOVIL%' THEN 'Dispositivo Móvil'
                    WHEN UPPER(dispositivo) LIKE '%TABLET%' THEN 'Tablet'
                    ELSE dispositivo 
                END as etiqueta, 
                COUNT(id_reproduccion) as valor
            FROM REPRODUCCIONES
            GROUP BY 
                CASE 
                    WHEN UPPER(dispositivo) LIKE '%TV%' THEN 'Televisor (Smart TV)'
                    WHEN UPPER(dispositivo) LIKE '%MÓVIL%' OR UPPER(dispositivo) LIKE '%MOVIL%' THEN 'Dispositivo Móvil'
                    WHEN UPPER(dispositivo) LIKE '%TABLET%' THEN 'Tablet'
                    ELSE dispositivo 
                END
            ORDER BY valor DESC
    """)
    for row in cursor.fetchall():
        print(row)
        
except Exception as e:
    print(e)
