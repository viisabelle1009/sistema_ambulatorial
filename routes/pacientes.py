from fastapi import APIRouter, Depends
from database import conectar
from schemas import PacienteCreate
from routes.login import obter_usuario_atual

router = APIRouter()

@router.get("/pacientes")
def listar_pacientes(usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_paciente, nome, cpf FROM pacientes")
    resultados = cursor.fetchall()
    pacientes = []
    for linha in resultados:
        pacientes.append({"id": linha[0], "nome": linha[1], "cpf": linha[2]})
    cursor.close()
    conexao.close()
    return {"total": len(pacientes), "pacientes": pacientes}

@router.post("/pacientes")
def criar_paciente(paciente: PacienteCreate, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO pacientes (nome, cpf, data_nascimento) VALUES (%s, %s, %s)"
        valores = (paciente.nome, paciente.cpf, paciente.data_nascimento)
        cursor.execute(sql, valores)
        conexao.commit()
        return {"mensagem": "Paciente criado com sucesso!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/pacientes/{id}")
def atualizar_paciente(id: int, paciente: PacienteCreate, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "UPDATE pacientes SET nome = %s, cpf = %s, data_nascimento = %s WHERE id = %s"
        valores = (paciente.nome, paciente.cpf, paciente.data_nascimento, id)
        cursor.execute(sql, valores)
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Paciente não encontrado"}
        return {"mensagem": f"Paciente {id} atualizado com sucesso"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/pacientes/{id}")
def deletar_paciente(id: int, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM pacientes WHERE id = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Paciente não encontrado"}
        return {"mensagem": f"Paciente {id} deletado com sucesso"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()
