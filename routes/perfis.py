from fastapi import APIRouter
from database import conectar
from schemas import PerfilCreate

router = APIRouter()

@router.get("/perfis")
def listar_perfis():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_perfil, nome FROM perfis")
    resultados = cursor.fetchall()
    perfis = [{"id": linha[0], "nome": linha[1]} for linha in resultados]
    cursor.close()
    conexao.close()
    return {"total": len(perfis), "perfis": perfis}

@router.post("/perfis")
def criar_perfil(perfil: PerfilCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("INSERT INTO perfis (nome) VALUES (%s)", (perfil.nome,))
        conexao.commit()
        return {"mensagem": "Perfil criado!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/perfis/{id}")
def atualizar_perfil(id: int, perfil: PerfilCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("UPDATE perfis SET nome = %s WHERE id_perfil = %s", (perfil.nome, id))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Perfil não encontrado"}
        return {"mensagem": f"Perfil {id} atualizado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/perfis/{id}")
def deletar_perfil(id: int):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM perfis WHERE id_perfil = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Perfil não encontrado"}
        return {"mensagem": f"Perfil {id} deletado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()