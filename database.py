import pymysql
import os
from dotenv import load_dotenv

load_dotenv()

def conectar():
    return pymysql.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "hospital_ambulatorial")
    )
