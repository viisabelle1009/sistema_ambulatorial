from fastapi import APIRouter, Depends, HTTPException
from database import conectar
from routes.login import obter_usuario_atual
from schemas import AgendamentoCreate
from datetime import datetime

router = APIRouter()
@router.post("/agendamentos")
def criar_agendamento(agendamento: AgendamentoCreate, usuario_atual = Depends(obter_usuario_atual)):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        paciente_existe(cursor, agendamento.id_paciente)      
        paciente_bloqueado(cursor, agendamento.id_paciente)  
        data_no_passado(agendamento.data_hora)
        primeiro_agendamento(cursor, agendamento.id_paciente, agendamento.tipo)
        
        if agendamento.tipo == 'consulta':
                 duplicidade_especialidade(cursor, agendamento.id_paciente, 
                                           agendamento.id_medico, agendamento.data_hora)     
            
                 if not agendamento.retorno:
                        intervalo_sete_dias(cursor, agendamento.id_paciente, 
                                            agendamento.id_medico, agendamento.data_hora)
                
        sql = """
            INSERT INTO agendamentos (id_paciente, tipo, id_medico, id_tipo_exame, id_pedido_exame, data_hora, retorno, id_agendamento_origem) 
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """
        valores = (
            agendamento.id_paciente, agendamento.tipo, 
            agendamento.id_medico, agendamento.id_tipo_exame, 
            agendamento.id_pedido_exame, agendamento.data_hora,
            agendamento.retorno, agendamento.id_agendamento_origem
        )
        cursor.execute(sql, valores)
        conexao.commit()
        
        return {"mensagem": "Agendamento criado!", "id": cursor.lastrowid}

    except Exception as e:
        conexao.rollback()
        
        if isinstance(e, HTTPException):
            raise e
            
        if "Duplicate entry" in str(e):
            raise HTTPException(status_code=400, detail="Horário indisponível: paciente ou médico já possui agendamento neste horário.")
            
        print(f"[ERRO INTERNO] Falha ao criar agendamento: {str(e)}")
        raise HTTPException(status_code=500, detail="Erro interno no servidor.")
    
    finally:
        cursor.close()
        conexao.close()        
        
def primeiro_agendamento (cursor, id_paciente, tipo):
    cursor.execute("""
            SELECT COUNT(*) FROM agendamentos 
            WHERE id_paciente = %s AND status IN ('marcado', 'realizado')
        """, (id_paciente,))
    total = cursor.fetchone()[0]
    if total == 0 and tipo != 'consulta':
         raise HTTPException(status_code=400, detail="O primeiro agendamento deve ser uma consulta.")
    
def duplicidade_especialidade(cursor, id_paciente, id_medico, data_hora):
    cursor.execute("SELECT id_especialidade FROM medicos WHERE id_medico = %s", (id_medico,))
    medico = cursor.fetchone()
    if not medico:
        raise HTTPException(status_code=404, detail="Médico não encontrado.")
    id_especialidade = medico[0]
    
    cursor.execute("""
        SELECT a.id_agendamento
        FROM agendamentos a
        JOIN medicos m ON a.id_medico = m.id_medico
        WHERE a.id_paciente = %s
          AND a.tipo = 'consulta'
          AND a.status = 'marcado'
          AND m.id_especialidade = %s
          AND DATE(a.data_hora) = DATE(%s)
    """, (id_paciente, id_especialidade, data_hora))
    
    if cursor.fetchone():
        raise HTTPException(status_code=400, detail="Paciente já possui consulta agendada para esta especialidade na mesma data.")

def intervalo_sete_dias (cursor, id_paciente, id_medico, data_hora):
    cursor.execute("""
        SELECT id_agendamento
        FROM agendamentos
        WHERE id_paciente = %s
          AND id_medico = %s
          AND tipo = 'consulta'
          AND status = 'marcado'
          AND ABS(DATEDIFF(data_hora, %s)) < 7
    """, (id_paciente, id_medico, data_hora))
    if cursor.fetchone():
        raise HTTPException(status_code=400, detail="Paciente deve aguardar 7 dias para consultar novamente com este médico.")

def paciente_bloqueado(cursor, id_paciente):
    cursor.execute("""
                   SELECT data_inicio, data_fim_prevista
                   FROM bloqueios
                   WHERE id_paciente = %s AND status ='ativo' AND CURDATE() BETWEEN data_inicio AND data_fim_prevista
                     """, (id_paciente,))
    bloqueio = cursor.fetchone()
    if bloqueio:
        data_inicio, data_fim_prevista = bloqueio
        raise HTTPException(status_code=400, detail=f"Paciente está bloqueado de {data_inicio} até {data_fim_prevista}.")

def paciente_existe(cursor, id_paciente):
    cursor.execute("SELECT id_paciente FROM pacientes WHERE id_paciente = %s", (id_paciente,))
    if not cursor.fetchone():
        raise HTTPException(status_code=404, detail="Paciente não encontrado.") 
    
def data_no_passado(data_hora): 
    agora = datetime.now(data_hora.tzinfo)
    if data_hora < agora:
        raise HTTPException(status_code=400, detail="A data e hora do agendamento não podem estar no passado.")