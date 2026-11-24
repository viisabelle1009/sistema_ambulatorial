from fastapi import APIRouter, Depends
from database import conectar
from routes.login import obter_usuario_atual
from schemas import UsuarioCreate
from auth import gerar_hash_senha

router = APIRouter()


@router.get("/usuarios")
def listar_usuarios(usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_usuario, nome, email, id_perfil, ativo FROM usuarios")
    resultados = cursor.fetchall()
    usuarios = []
    for linha in resultados:
        usuarios.append({
            "id": linha[0], "nome": linha[1], "email": linha[2], 
            "id_perfil": linha[3], "ativo": bool(linha[4])
        })
    cursor.close()
    conexao.close()
    return {"total": len(usuarios), "usuarios": usuarios}

@router.post("/usuarios")
def criar_usuario(user: UsuarioCreate, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        senha_hash = gerar_hash_senha(user.senha) 
        sql = "INSERT INTO usuarios (nome, email, senha_hash, id_perfil, id_medico, ativo) VALUES (%s, %s, %s, %s, %s, %s)"
        valores = (user.nome, user.email, senha_hash, user.id_perfil, user.id_medico, user.ativo)
        cursor.execute(sql, valores)
        conexao.commit()
        return {"mensagem": "Usuário criado!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/usuarios/{id}")
def atualizar_usuario(id: int, user: UsuarioCreate, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        senha_hash = gerar_hash_senha(user.senha)
        sql = "UPDATE usuarios SET nome=%s, email=%s, senha_hash=%s, id_perfil=%s, id_medico=%s, ativo=%s WHERE id_usuario=%s"
        valores = (user.nome, user.email, senha_hash, user.id_perfil, user.id_medico, user.ativo, id)
        cursor.execute(sql, valores)
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Usuário não encontrado"}
        return {"mensagem": f"Usuário {id} atualizado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/usuarios/{id}")
def deletar_usuario(id: int, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM usuarios WHERE id_usuario = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Usuário não encontrado"}
        return {"mensagem": f"Usuário {id} deletado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()