"""
Rotas de marcação — usadas pela app Flutter (cliente).
Aqui não há login: o cliente escolhe serviço, staff, dia e hora livre.
"""

from datetime import date, datetime, timedelta, time as time_type
from typing import List

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from database import get_db
import models
import schemas
import email_utils

router = APIRouter()


# ---------- Consulta (o que o cliente vê antes de marcar) ----------

@router.get("/servicos", response_model=List[schemas.ServicoOut])
def listar_servicos_ativos(db: Session = Depends(get_db)):
    """Serviços que o cliente pode escolher."""
    return db.query(models.Servico).filter(models.Servico.ativo == True).all()


@router.get("/staff/{servico_id}", response_model=List[schemas.StaffOut])
def listar_staff_do_servico(servico_id: int, db: Session = Depends(get_db)):
    """Que staff presta este serviço (para o cliente escolher)."""
    servico = db.query(models.Servico).filter(models.Servico.id == servico_id).first()
    if not servico:
        raise HTTPException(status_code=404, detail="Serviço não encontrado")

    staff_ids = [
        assoc.staff_id
        for assoc in db.query(models.StaffServico).filter_by(servico_id=servico_id).all()
    ]
    return (
        db.query(models.Staff)
        .filter(models.Staff.id.in_(staff_ids), models.Staff.ativo == True)
        .all()
    )


# ---------- Cálculo de slots livres ----------

def calcular_slots_livres(
    db: Session, staff_id: int, servico_id: int, dia: date
) -> List[time_type]:
    """
    Cruza o horário de trabalho do staff nesse dia da semana com as
    marcações já existentes, e devolve os horários de início ainda livres.
    """
    servico = db.query(models.Servico).filter(models.Servico.id == servico_id).first()
    if not servico:
        raise HTTPException(status_code=404, detail="Serviço não encontrado")

    duracao = timedelta(minutes=servico.duracao_minutos)

    # dia.weekday(): Segunda=0 ... Domingo=6 — mesma convenção que usamos em Horario.dia_semana
    horarios_do_dia = (
        db.query(models.Horario)
        .filter(models.Horario.staff_id == staff_id, models.Horario.dia_semana == dia.weekday())
        .all()
    )
    if not horarios_do_dia:
        return []  # staff não trabalha neste dia

    # Marcações já existentes do staff nesse dia (exceto canceladas)
    marcacoes_existentes = (
        db.query(models.Marcacao)
        .filter(
            models.Marcacao.staff_id == staff_id,
            models.Marcacao.data == dia,
            models.Marcacao.estado != "cancelada",
        )
        .all()
    )

    # Convertemos marcações para intervalos datetime, mais fácil de comparar
    ocupados = [
        (datetime.combine(dia, m.hora_inicio), datetime.combine(dia, m.hora_fim))
        for m in marcacoes_existentes
    ]

    agora = datetime.now()
    slots_livres: List[time_type] = []

    for bloco in horarios_do_dia:
        cursor = datetime.combine(dia, bloco.hora_inicio)
        fim_bloco = datetime.combine(dia, bloco.hora_fim)

        while cursor + duracao <= fim_bloco:
            fim_candidato = cursor + duracao

            # não sugerir horários já passados (se for hoje)
            if cursor < agora:
                cursor += duracao
                continue

            sobrepoe = any(
                cursor < fim_ocupado and fim_candidato > inicio_ocupado
                for inicio_ocupado, fim_ocupado in ocupados
            )
            if not sobrepoe:
                slots_livres.append(cursor.time())

            cursor += duracao

    return slots_livres


@router.get("/slots", response_model=List[time_type])
def obter_slots_livres(
    staff_id: int = Query(...),
    servico_id: int = Query(...),
    dia: date = Query(..., description="Formato AAAA-MM-DD"),
    db: Session = Depends(get_db),
):
    staff = db.query(models.Staff).filter(models.Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")
    if dia < date.today():
        raise HTTPException(status_code=400, detail="Não é possível marcar em dias passados")

    return calcular_slots_livres(db, staff_id, servico_id, dia)


# ---------- Criar marcação ----------

@router.post("/marcacoes", response_model=schemas.MarcacaoOut)
def criar_marcacao(dados: schemas.MarcacaoCriar, db: Session = Depends(get_db)):
    servico = db.query(models.Servico).filter(models.Servico.id == dados.servico_id).first()
    if not servico:
        raise HTTPException(status_code=404, detail="Serviço não encontrado")

    staff = db.query(models.Staff).filter(models.Staff.id == dados.staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")

    # Revalida que o slot pedido ainda está livre (evita 2 clientes marcarem o mesmo horário
    # em simultâneo, ex: ambos a ver a mesma lista de slots ao mesmo tempo)
    slots_livres = calcular_slots_livres(db, dados.staff_id, dados.servico_id, dados.data)
    if dados.hora_inicio not in slots_livres:
        raise HTTPException(
            status_code=409,
            detail="Este horário deixou de estar disponível. Escolhe outro.",
        )

    hora_fim = (
        datetime.combine(dados.data, dados.hora_inicio)
        + timedelta(minutes=servico.duracao_minutos)
    ).time()

    nova = models.Marcacao(
        cliente_nome=dados.cliente_nome,
        cliente_email=dados.cliente_email,
        cliente_telefone=dados.cliente_telefone,
        staff_id=dados.staff_id,
        servico_id=dados.servico_id,
        data=dados.data,
        hora_inicio=dados.hora_inicio,
        hora_fim=hora_fim,
        notas=dados.notas,
    )
    db.add(nova)
    db.commit()
    db.refresh(nova)

    if nova.cliente_email:
        email_utils.enviar_confirmacao_marcacao(nova, servico, staff)

    return nova


@router.delete("/marcacoes/{marcacao_id}")
def cancelar_marcacao(marcacao_id: int, db: Session = Depends(get_db)):
    """Permite ao cliente cancelar a própria marcação (ex: a partir de um link no email)."""
    marcacao = db.query(models.Marcacao).filter(models.Marcacao.id == marcacao_id).first()
    if not marcacao:
        raise HTTPException(status_code=404, detail="Marcação não encontrada")
    marcacao.estado = "cancelada"
    db.commit()
    return {"ok": True}
