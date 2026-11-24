from fastapi import APIRouter, Depends
from database import conectar
from routes.login import obter_usuario_atual
from schemas import AgendamentoCreate
from datetime import datetime

router = APIRouter()

@router.get("/agendamentos")
def listar_agendamentos(usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("""
        SELECT id_agendamento, id_paciente, tipo, id_medico, data_hora, status, retorno 
        FROM agendamentos
    """)
    resultados = cursor.fetchall()
    agendamentos = []
    for linha in resultados:
        agendamentos.append({
            "id": linha[0], "id_paciente": linha[1], "tipo": linha[2],
            "id_medico": linha[3], "data_hora": str(linha[4]), 
            "status": linha[5], "retorno": bool(linha[6])
        })
    cursor.close()
    conexao.close()
    return {"total": len(agendamentos), "agendamentos": agendamentos}

@router.post("/agendamentos")
def criar_agendamento(agendamento: AgendamentoCreate, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    
    try:
        # [AQUI VÃO ENTRAR AS REGRAS DE NEGÓCIO DEPOIS]
        # Por enquanto, insere direto.
        
        sql = """
            INSERT INTO agendamentos (id_paciente, tipo, id_medico, id_tipo_exame, data_hora) 
            VALUES (%s, %s, %s, %s, %s)
        """
        valores = (
            agendamento.id_paciente, agendamento.tipo, 
            agendamento.id_medico, agendamento.id_tipo_exame, 
            agendamento.data_hora
        )
        cursor.execute(sql, valores)
        conexao.commit()
        return {"mensagem": "Agendamento criado!", "id": cursor.lastrowid}
        
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/agendamentos/{id}")
def atualizar_status(id: int, status: str, usuario_atual: str = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        # Atualiza apenas o status (ex: marcar como 'realizado' ou 'cancelado')
        cursor.execute("UPDATE agendamentos SET status = %s WHERE id_agendamento = %s", (status, id))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Agendamento não encontrado"}
        return {"mensagem": f"Status do agendamento {id} atualizado para {status}!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()