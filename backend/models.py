"""
Modelos da base de dados (equivalente às tuas "classes" de model no Flutter,
mas aqui o SQLAlchemy trata da parte de guardar/ler da BD por nós).
"""

from datetime import datetime, timezone
from sqlalchemy import (
    Column, Integer, String, Float, Boolean, Date, Time, DateTime,
    ForeignKey, Text
)
from sqlalchemy.orm import relationship, DeclarativeBase


def agora_utc() -> datetime:
    """datetime.utcnow() está deprecated desde o Python 3.12 — usamos isto em vez disso."""
    return datetime.now(timezone.utc)


class Base(DeclarativeBase):
    pass


class Staff(Base):
    """Um funcionário/prestador de serviço, com a sua própria agenda."""
    __tablename__ = "staff"

    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String(100), nullable=False)
    email = Column(String(150), nullable=True)
    telefone = Column(String(20), nullable=True)
    ativo = Column(Boolean, default=True)  # permite "desativar" staff sem apagar histórico

    # Relações: um staff tem vários horários e vários serviços que presta
    horarios = relationship("Horario", back_populates="staff", cascade="all, delete-orphan")
    servicos = relationship("StaffServico", back_populates="staff", cascade="all, delete-orphan")
    marcacoes = relationship("Marcacao", back_populates="staff")


class Servico(Base):
    """Um serviço disponível (ex: Corte, Barba, Manicure)."""
    __tablename__ = "servicos"

    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String(100), nullable=False)
    duracao_minutos = Column(Integer, nullable=False)  # define o tamanho do slot
    preco = Column(Float, nullable=True)
    ativo = Column(Boolean, default=True)

    staff_que_presta = relationship("StaffServico", back_populates="servico", cascade="all, delete-orphan")
    marcacoes = relationship("Marcacao", back_populates="servico")


class StaffServico(Base):
    """
    Tabela de ligação: que staff presta que serviços.
    (um staff pode prestar vários serviços, um serviço pode ser prestado por vários staff)
    """
    __tablename__ = "staff_servicos"

    id = Column(Integer, primary_key=True, index=True)
    staff_id = Column(Integer, ForeignKey("staff.id"), nullable=False)
    servico_id = Column(Integer, ForeignKey("servicos.id"), nullable=False)

    staff = relationship("Staff", back_populates="servicos")
    servico = relationship("Servico", back_populates="staff_que_presta")


class Horario(Base):
    """
    Disponibilidade semanal de um staff.
    Ex: Staff X, dia_semana=1 (Terça), 09:00 às 18:00
    dia_semana: 0=Segunda ... 6=Domingo
    """
    __tablename__ = "horarios"

    id = Column(Integer, primary_key=True, index=True)
    staff_id = Column(Integer, ForeignKey("staff.id"), nullable=False)
    dia_semana = Column(Integer, nullable=False)  # 0-6
    hora_inicio = Column(Time, nullable=False)
    hora_fim = Column(Time, nullable=False)

    staff = relationship("Staff", back_populates="horarios")


class Marcacao(Base):
    """Uma marcação feita por um cliente."""
    __tablename__ = "marcacoes"

    id = Column(Integer, primary_key=True, index=True)

    # Dados do cliente (sem precisar de conta/login)
    cliente_nome = Column(String(100), nullable=False)
    cliente_email = Column(String(150), nullable=True)
    cliente_telefone = Column(String(20), nullable=True)

    staff_id = Column(Integer, ForeignKey("staff.id"), nullable=False)
    servico_id = Column(Integer, ForeignKey("servicos.id"), nullable=False)

    data = Column(Date, nullable=False)
    hora_inicio = Column(Time, nullable=False)
    hora_fim = Column(Time, nullable=False)  # calculado a partir da duração do serviço

    estado = Column(String(20), default="confirmada")  # confirmada | cancelada
    notas = Column(Text, nullable=True)

    lembrete_enviado = Column(Boolean, default=False)
    criada_em = Column(DateTime, default=agora_utc)

    staff = relationship("Staff", back_populates="marcacoes")
    servico = relationship("Servico", back_populates="marcacoes")