"""
Scheduler — corre em background dentro do próprio processo da API,
a verificar de X em X tempo se há marcações próximas para lembrar.
"""

from datetime import datetime, timedelta

from apscheduler.schedulers.background import BackgroundScheduler

from database import SessionLocal
import models
import email_utils

# De quanto em quanto tempo o scheduler verifica marcações (minutos)
INTERVALO_VERIFICACAO_MINUTOS = 60

# Quantas horas antes da marcação o lembrete deve ser enviado
ANTECEDENCIA_LEMBRETE_HORAS = 24


def verificar_e_enviar_lembretes():
    """
    Procura marcações confirmadas, ainda sem lembrete enviado, cuja hora de
    início cai dentro da janela [agora, agora + ANTECEDENCIA_LEMBRETE_HORAS].
    """
    db = SessionLocal()
    try:
        agora = datetime.now()
        limite = agora + timedelta(hours=ANTECEDENCIA_LEMBRETE_HORAS)

        candidatas = (
            db.query(models.Marcacao)
            .filter(
                models.Marcacao.estado == "confirmada",
                models.Marcacao.lembrete_enviado == False,
            )
            .all()
        )

        for marcacao in candidatas:
            inicio = datetime.combine(marcacao.data, marcacao.hora_inicio)
            if agora <= inicio <= limite:
                if not marcacao.cliente_email:
                    # sem email não há como avisar — marca como "enviado" para não voltar
                    # a tentar sempre; podes trocar isto por lógica de SMS no futuro
                    marcacao.lembrete_enviado = True
                    continue

                servico = db.query(models.Servico).filter(
                    models.Servico.id == marcacao.servico_id
                ).first()
                staff = db.query(models.Staff).filter(
                    models.Staff.id == marcacao.staff_id
                ).first()

                enviado = email_utils.enviar_lembrete_marcacao(marcacao, servico, staff)
                if enviado:
                    marcacao.lembrete_enviado = True

        db.commit()
    finally:
        db.close()


scheduler = BackgroundScheduler()


def iniciar_scheduler():
    """Chamado uma vez no arranque da API (ver main.py)."""
    scheduler.add_job(
        verificar_e_enviar_lembretes,
        "interval",
        minutes=INTERVALO_VERIFICACAO_MINUTOS,
        id="lembretes_marcacoes",
        replace_existing=True,
    )
    scheduler.start()
    print(f"[scheduler] A verificar lembretes a cada {INTERVALO_VERIFICACAO_MINUTOS} min.")
