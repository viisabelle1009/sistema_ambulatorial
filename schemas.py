from pydantic import BaseModel
from typing import Optional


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
    tipo: str  # 'consulta' ou 'exame'
    id_medico: Optional[int] = None
    id_tipo_exame: Optional[int] = None
    data_hora: str