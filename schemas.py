from pydantic import BaseModel, model_validator, Field
from fastapi import Depends
from typing import Optional, Literal
from datetime import datetime 


class PacienteCreate(BaseModel):
    nome: str
    cpf: str
    data_nascimento: str

class EspecialidadeCreate(BaseModel):
    nome: str
    permite_sexo: Optional[str] = "AMBOS"
    idade_minima: Optional[int] = None
    idade_maxima: Optional[int] = None

class MedicoCreate(BaseModel):
    nome: str
    crm: str
    id_especialidade: int
    ativo: Optional[bool] = True

class PerfilCreate(BaseModel):
    nome: str

class UsuarioCreate(BaseModel):
    nome: str
    email: str
    senha: str
    id_perfil: int
    id_medico: Optional[int] = None
    ativo: Optional[bool] = True

class ConsultaCreate(BaseModel):
    id_agendamento: int
    data_hora: str
    observacoes: Optional[str] = None
    diagnostico: Optional[str] = None

class TipoExameCreate(BaseModel):
    nome: str
    descricao: Optional[str] = None

class ExameCreate(BaseModel):
    id_consulta: int
    id_tipo_exame: int
    data_realizacao: Optional[str] = None
    resultado: Optional[str] = None

class AgendaMedicaCreate(BaseModel):
    id_medico: int
    dia_semana: int
    hora_inicio: str
    hora_fim: str

class AltaCreate(BaseModel):
    id_paciente: int
    data_alta: str
    motivo: str

class AgendamentoCreate(BaseModel):
   id_paciente: int
   tipo:Literal['consulta','exame']
   id_medico: Optional[int] = None
   id_tipo_exame: Optional[int] = None
   id_pedido_exame: Optional[int] = None
   data_hora: datetime
   retorno: bool = False
   
   model_config = {
       "json_schema_extra": {
           "examples": [
               {
                   "id_paciente": 12,
                   "tipo": "exame",
                   "id_tipo_exame": 1,
                   "id_pedido_exame": 1,
                   "data_hora": "2026-12-07T09:00:00",
                   "retorno": False
               }
           ]
       }
   }
   
   
   id_agendamento_origem: Optional[int] = None

   @model_validator(mode="after")
   def validar_regras_por_tipo(self):
       # Regra para Consulta
       if self.tipo == 'consulta':
           if not self.id_medico:
               raise ValueError('Consulta exige id_medico.')
           if self.id_tipo_exame or self.id_pedido_exame:
               raise ValueError('Consulta não pode ter campos de exame.')

       # Regra para Exame
       elif self.tipo == 'exame':
           if not self.id_tipo_exame or not self.id_pedido_exame:
               raise ValueError('Exame exige id_tipo_exame e id_pedido_exame.')
           if self.id_medico:
               raise ValueError('Exame não pode ter id_medico.')
           if self.id_agendamento_origem:
               raise ValueError('Exame não deve ter id_agendamento_origem (use id_pedido_exame).')

       # Regra para Retorno (Independente se consulta ou exame, mas faz sentido clínico para consulta)
       if self.retorno:
           if self.tipo != 'consulta':
               raise ValueError('Apenas consultas podem ser marcadas como retorno.')
           if not self.id_agendamento_origem:
               raise ValueError('Consulta de retorno exige o id_agendamento_origem.')

       return self
    
    
    
    