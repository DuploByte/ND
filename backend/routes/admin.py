"""
Rotas de administração — para a tua app admin (PC) geres staff, serviços
e horários. Cliente final não mexe aqui.
"""

from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
import models
import schemas

router = APIRouter()


# ---------- Staff ----------

@router.post("/staff", response_model=schemas.StaffOut)
def criar_staff(dados: schemas.StaffCriar, db: Session = Depends(get_db)):
    novo = models.Staff(**dados.model_dump())
    db.add(novo)
    db.commit()
    db.refresh(novo)
    return novo


@router.get("/staff", response_model=List[schemas.StaffOut])
def listar_staff(db: Session = Depends(get_db)):
    return db.query(models.Staff).all()


@router.get("/staff/{staff_id}", response_model=schemas.StaffOut)
def obter_staff(staff_id: int, db: Session = Depends(get_db)):
    staff = db.query(models.Staff).filter(models.Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")
    return staff


@router.put("/staff/{staff_id}", response_model=schemas.StaffOut)
def atualizar_staff(staff_id: int, dados: schemas.StaffAtualizar, db: Session = Depends(get_db)):
    staff = db.query(models.Staff).filter(models.Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")
    for campo, valor in dados.model_dump(exclude_unset=True).items():
        setattr(staff, campo, valor)
    db.commit()
    db.refresh(staff)
    return staff


@router.delete("/staff/{staff_id}")
def apagar_staff(staff_id: int, db: Session = Depends(get_db)):
    staff = db.query(models.Staff).filter(models.Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")
    db.delete(staff)
    db.commit()
    return {"ok": True}


# ---------- Servico ----------

@router.post("/servicos", response_model=schemas.ServicoOut)
def criar_servico(dados: schemas.ServicoCriar, db: Session = Depends(get_db)):
    novo = models.Servico(**dados.model_dump())
    db.add(novo)
    db.commit()
    db.refresh(novo)
    return novo


@router.get("/servicos", response_model=List[schemas.ServicoOut])
def listar_servicos(db: Session = Depends(get_db)):
    return db.query(models.Servico).all()


@router.put("/servicos/{servico_id}", response_model=schemas.ServicoOut)
def atualizar_servico(servico_id: int, dados: schemas.ServicoAtualizar, db: Session = Depends(get_db)):
    servico = db.query(models.Servico).filter(models.Servico.id == servico_id).first()
    if not servico:
        raise HTTPException(status_code=404, detail="Serviço não encontrado")
    for campo, valor in dados.model_dump(exclude_unset=True).items():
        setattr(servico, campo, valor)
    db.commit()
    db.refresh(servico)
    return servico


@router.delete("/servicos/{servico_id}")
def apagar_servico(servico_id: int, db: Session = Depends(get_db)):
    servico = db.query(models.Servico).filter(models.Servico.id == servico_id).first()
    if not servico:
        raise HTTPException(status_code=404, detail="Serviço não encontrado")
    db.delete(servico)
    db.commit()
    return {"ok": True}


# ---------- StaffServico (associar que staff presta que serviço) ----------

@router.post("/staff-servicos")
def associar_staff_servico(dados: schemas.StaffServicoCriar, db: Session = Depends(get_db)):
    staff = db.query(models.Staff).filter(models.Staff.id == dados.staff_id).first()
    servico = db.query(models.Servico).filter(models.Servico.id == dados.servico_id).first()
    if not staff or not servico:
        raise HTTPException(status_code=404, detail="Staff ou serviço não encontrado")

    ja_existe = db.query(models.StaffServico).filter_by(
        staff_id=dados.staff_id, servico_id=dados.servico_id
    ).first()
    if ja_existe:
        raise HTTPException(status_code=400, detail="Associação já existe")

    nova = models.StaffServico(staff_id=dados.staff_id, servico_id=dados.servico_id)
    db.add(nova)
    db.commit()
    return {"ok": True}


@router.delete("/staff-servicos")
def remover_staff_servico(staff_id: int, servico_id: int, db: Session = Depends(get_db)):
    assoc = db.query(models.StaffServico).filter_by(
        staff_id=staff_id, servico_id=servico_id
    ).first()
    if not assoc:
        raise HTTPException(status_code=404, detail="Associação não encontrada")
    db.delete(assoc)
    db.commit()
    return {"ok": True}


# ---------- Horario ----------

@router.post("/horarios", response_model=schemas.HorarioOut)
def criar_horario(dados: schemas.HorarioCriar, db: Session = Depends(get_db)):
    staff = db.query(models.Staff).filter(models.Staff.id == dados.staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff não encontrado")

    novo = models.Horario(**dados.model_dump())
    db.add(novo)
    db.commit()
    db.refresh(novo)
    return novo


@router.get("/horarios/{staff_id}", response_model=List[schemas.HorarioOut])
def listar_horarios_staff(staff_id: int, db: Session = Depends(get_db)):
    return db.query(models.Horario).filter(models.Horario.staff_id == staff_id).all()


@router.delete("/horarios/{horario_id}")
def apagar_horario(horario_id: int, db: Session = Depends(get_db)):
    horario = db.query(models.Horario).filter(models.Horario.id == horario_id).first()
    if not horario:
        raise HTTPException(status_code=404, detail="Horário não encontrado")
    db.delete(horario)
    db.commit()
    return {"ok": True}


# ---------- Marcações (vista de admin, ex: ver todas / cancelar) ----------

@router.get("/marcacoes", response_model=List[schemas.MarcacaoOut])
def listar_marcacoes(db: Session = Depends(get_db)):
    return db.query(models.Marcacao).order_by(models.Marcacao.data, models.Marcacao.hora_inicio).all()


@router.delete("/marcacoes/{marcacao_id}")
def cancelar_marcacao(marcacao_id: int, db: Session = Depends(get_db)):
    marcacao = db.query(models.Marcacao).filter(models.Marcacao.id == marcacao_id).first()
    if not marcacao:
        raise HTTPException(status_code=404, detail="Marcação não encontrada")
    marcacao.estado = "cancelada"
    db.commit()
    return {"ok": True}
