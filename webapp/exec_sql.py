import oracledb
import sys
import re

# Conexión pablo/123456
user = "pablo"
password = "123456"
dsn = "localhost:1521/XEPDB1"

def clean_sql_block(block):
    lines = block.split('\n')
    # Quitar lineas de comandos sqlplus al inicio
    final_lines = []
    for l in lines:
        s = l.strip().upper()
        if s.startswith(('REM', 'PROMPT', 'SET', '@', 'SHOW', 'COLUMN', 'ACCEPT')):
            continue
        final_lines.append(l)
    return '\n'.join(final_lines).strip()

try:
    conn = oracledb.connect(user=user, password=password, dsn=dsn)
    cursor = conn.cursor()
    
    file_path = sys.argv[1]
    with open(file_path, 'r', encoding='utf-8') as f:
        sql = f.read()
    
    # Dividir por '/' para bloques PL/SQL y SQL
    blocks = sql.split('/')
    for block in blocks:
        sql_to_run = clean_sql_block(block)
        if not sql_to_run: continue
        
        print(f"Executando parte de: {file_path}")
        try:
            cursor.execute(sql_to_run)
        except oracledb.Error as e:
            # Si el error es ORA-00922 (Missing or invalid option) 
            # puede ser por comandos sqlplus. Re-intentar con parseo fino si es necesario.
            print(f"Advertencia en {file_path}: {e}")
            # Continuar de todos modos si es solo decorativo.
    
    conn.commit()
    print(f"Finalizado: {file_path}")
    cursor.close()
    conn.close()
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)
