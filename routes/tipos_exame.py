from fastapi import APIRouter
from database import conectar
from schemas import TipoExameCreate

router = APIRouter()

@router.get("/tipos_exame")
def listar_tipos_exame():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_tipo_exame, nome, descricao FROM tipos_exame")
    res = cursor.fetchall()
    tipos = [{"id": l[0], "nome": l[1], "descricao": l[2]} for l in res]
    cursor.close()
    conexao.close()
    return {"total": len(tipos), "tipos": tipos}

@router.post("/tipos_exame")
def criar_tipo_exame(t: TipoExameCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO tipos_exame (nome, descricao) VALUES (%s, %s)"
        cursor.execute(sql, (t.nome, t.descricao))
        conexao.commit()
        return {"mensagem": "Tipo de exame criado!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()