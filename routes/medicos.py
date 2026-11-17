from fastapi import APIRouter
from database import conectar
from schemas import MedicoCreate

router = APIRouter()

@router.get("/medicos")
def listar_medicos():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_medico, nome, crm, id_especialidade, ativo FROM medicos")
    resultados = cursor.fetchall()
    medicos = []
    for linha in resultados:
        medicos.append({
            "id": linha[0],
            "nome": linha[1],
            "crm": linha[2],
            "id_especialidade": linha[3],
            "ativo": bool(linha[4])
        })
    cursor.close()
    conexao.close()
    return {"total": len(medicos), "medicos": medicos}

@router.post("/medicos")
def criar_medico(medico: MedicoCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO medicos (nome, crm, id_especialidade, ativo) VALUES (%s, %s, %s, %s)"
        valores = (medico.nome, medico.crm, medico.id_especialidade, medico.ativo)
        cursor.execute(sql, valores)
        conexao.commit()
        return {"mensagem": "Médico criado!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()
    
@router.put("/medicos/{id}")
def atualizar_medico(id: int, medico: MedicoCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "UPDATE medicos SET nome=%s, crm=%s, id_especialidade=%s, ativo=%s WHERE id_medico=%s"
        valores = (medico.nome, medico.crm, medico.id_especialidade, medico.ativo, id)
        cursor.execute(sql, valores)
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Médico não encontrado"}
        return {"mensagem": f"Médico {id} atualizado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/medicos/{id}")
def deletar_medico(id: int):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM medicos WHERE id_medico = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Médico não encontrado"}
        return {"mensagem": f"Médico {id} deletado!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()