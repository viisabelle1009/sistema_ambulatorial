from fastapi import APIRouter
from database import conectar
from schemas import ConsultaCreate

router = APIRouter()

@router.get("/consultas")
def listar_consultas():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_consulta, id_agendamento, data_hora, observacoes, diagnostico FROM consultas")
    res = cursor.fetchall()
    consultas = [{"id": l[0], "id_agendamento": l[1], "data_hora": l[2], "observacoes": l[3], "diagnostico": l[4]} for l in res]
    cursor.close()
    conexao.close()
    return {"total": len(consultas), "consultas": consultas}

@router.post("/consultas")
def criar_consulta(c: ConsultaCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO consultas (id_agendamento, data_hora, observacoes, diagnostico) VALUES (%s, %s, %s, %s)"
        cursor.execute(sql, (c.id_agendamento, c.data_hora, c.observacoes, c.diagnostico))
        conexao.commit()
        return {"mensagem": "Consulta criada!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()