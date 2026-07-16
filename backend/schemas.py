"""
Schemas Pydantic — definem o "formato" dos dados que entram e saem da API.
(equivalente aos teus modelos com fromJson/toJson no Flutter, mas o Pydantic
faz a validação automaticamente)
"""

from datetime import date, time, datetime
from typing import Optional, List
from pydantic import BaseModel, ConfigDict


# ---------- Staff ----------

class StaffBase(BaseModel):
    nome: str
    email: Optional[str] = None
    telefone: Optional[str] = None


class StaffCriar(StaffBase):
    pass


class StaffAtualizar(BaseModel):
    nome: Optional[str] = None
    email: Optional[str] = None
    telefone: Optional[str] = None
    ativo: Optional[bool] = None


class StaffOut(StaffBase):
    model_config = ConfigDict(from_attributes=True)
    id: int
    ativo: bool


# ---------- Servico ----------

class ServicoBase(BaseModel):
    nome: str
    duracao_minutos: int
    preco: Optional[float] = None


class ServicoCriar(ServicoBase):
    pass


class ServicoAtualizar(BaseModel):
    nome: Optional[str] = None
    duracao_minutos: Optional[int] = None
    preco: Optional[float] = None
    ativo: Optional[bool] = None


class ServicoOut(ServicoBase):
    model_config = ConfigDict(from_attributes=True)
    id: int
    ativo: bool


# ---------- StaffServico (associar staff <-> serviços) ----------

class StaffServicoCriar(BaseModel):
    staff_id: int
    servico_id: int


# ---------- Horario ----------

class HorarioBase(BaseModel):
    dia_semana: int  # 0=Segunda ... 6=Domingo
    hora_inicio: time
    hora_fim: time


class HorarioCriar(HorarioBase):
    staff_id: int


class HorarioOut(HorarioBase):
    model_config = ConfigDict(from_attributes=True)
    id: int
    staff_id: int


# ---------- Marcacao ----------

class MarcacaoBase(BaseModel):
    cliente_nome: str
    cliente_email: Optional[str] = None
    cliente_telefone: Optional[str] = None
    staff_id: int
    servico_id: int
    data: date
    hora_inicio: time


class MarcacaoCriar(MarcacaoBase):
    notas: Optional[str] = None


class MarcacaoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    cliente_nome: str
    cliente_email: Optional[str] = None
    cliente_telefone: Optional[str] = None
    staff_id: int
    servico_id: int
    data: date
    hora_inicio: time
    hora_fim: time
    estado: str
    notas: Optional[str] = None
    lembrete_enviado: bool
    criada_em: datetime
