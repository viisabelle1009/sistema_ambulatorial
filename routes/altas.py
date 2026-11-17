from fastapi import APIRouter
from database import conectar
from schemas import AltaCreate

router = APIRouter()

@router.get("/altas")
def listar_altas():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_alta, id_paciente, data_alta, motivo FROM altas")
    res = cursor.fetchall()
    altas = [{"id": l[0], "id_paciente": l[1], "data_alta": str(l[2]), "motivo": l[3]} for l in res]
    cursor.close()
    conexao.close()
    return {"total": len(altas), "altas": altas}

@router.post("/altas")
def criar_alta(a: AltaCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO altas (id_paciente, data_alta, motivo) VALUES (%s, %s, %s)"
        cursor.execute(sql, (a.id_paciente, a.data_alta, a.motivo))
        conexao.commit()
        return {"mensagem": "Alta registrada!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/altas/{id}")
def atualizar_alta(id: int, alta: AltaCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "UPDATE altas SET id_paciente=%s, data_alta=%s, motivo=%s WHERE id_alta=%s"
        valores = (alta.id_paciente, alta.data_alta, alta.motivo, id)
        cursor.execute(sql, valores)
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Alta não encontrada"}
        return {"mensagem": f"Alta {id} atualizada!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/altas/{id}")
def deletar_alta(id: int):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM altas WHERE id_alta = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Alta não encontrada"}
        return {"mensagem": f"Alta {id} deletada!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()