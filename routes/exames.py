from fastapi import APIRouter
from database import conectar
from schemas import ExameCreate

router = APIRouter()

@router.get("/exames")
def listar_exames():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_exame, id_consulta, id_tipo_exame, data_realizacao, resultado FROM exames")
    res = cursor.fetchall()
    exames = [{"id": l[0], "id_consulta": l[1], "id_tipo_exame": l[2], "data_realizacao": l[3], "resultado": l[4]} for l in res]
    cursor.close()
    conexao.close()
    return {"total": len(exames), "exames": exames}

@router.post("/exames")
def criar_exame(e: ExameCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO exames (id_consulta, id_tipo_exame, data_realizacao, resultado) VALUES (%s, %s, %s, %s)"
        cursor.execute(sql, (e.id_consulta, e.id_tipo_exame, e.data_realizacao, e.resultado))
        conexao.commit()
        return {"mensagem": "Exame criado!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()