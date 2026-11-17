from fastapi import APIRouter
from database import conectar
from schemas import AgendaMedicaCreate

router = APIRouter()

@router.get("/agenda_medica")
def listar_agenda():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_agenda, id_medico, dia_semana, hora_inicio, hora_fim FROM agenda_medica")
    res = cursor.fetchall()
    agenda = [{"id": l[0], "id_medico": l[1], "dia_semana": l[2], "hora_inicio": str(l[3]), "hora_fim": str(l[4])} for l in res]
    cursor.close()
    conexao.close()
    return {"total": len(agenda), "agenda": agenda}

@router.post("/agenda_medica")
def criar_agenda(a: AgendaMedicaCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO agenda_medica (id_medico, dia_semana, hora_inicio, hora_fim) VALUES (%s, %s, %s, %s)"
        cursor.execute(sql, (a.id_medico, a.dia_semana, a.hora_inicio, a.hora_fim))
        conexao.commit()
        return {"mensagem": "Agenda criada!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()