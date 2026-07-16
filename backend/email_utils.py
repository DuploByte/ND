"""
Envio de emails — confirmação de marcação e lembretes.

Usamos a API HTTP do Brevo em vez de SMTP porque o Render (plano free)
bloqueia saída para as portas SMTP (25, 465, 587). A API do Brevo usa HTTPS
normal (porta 443), que não é bloqueada.

Variáveis de ambiente necessárias (define-as no Render, em Environment):

    BREVO_API_KEY=xkeysib-...
    EMAIL_FROM_NOME=Nature Derme
    EMAIL_FROM_EMAIL=o-teu-email-verificado@gmail.com

O EMAIL_FROM_EMAIL tem de ser o mesmo email que verificaste como
"Remetente" no Brevo.
"""

import os

import requests
from dotenv import load_dotenv

load_dotenv()

BREVO_API_KEY = os.getenv("BREVO_API_KEY")
EMAIL_FROM_NOME = os.getenv("EMAIL_FROM_NOME", "Nature Derme")
EMAIL_FROM_EMAIL = os.getenv("EMAIL_FROM_EMAIL")

BREVO_URL = "https://api.brevo.com/v3/smtp/email"


def enviar_email(destinatario: str, assunto: str, corpo_html: str) -> bool:
    """
    Envia um email através da API do Brevo. Devolve True se enviou, False
    se falhou (nunca levanta exceção — um email falhado não deve derrubar
    o resto do pedido à API).
    """
    if not BREVO_API_KEY or not EMAIL_FROM_EMAIL:
        print("[email_utils] Brevo não configurado (falta BREVO_API_KEY ou EMAIL_FROM_EMAIL) — email não enviado.")
        return False

    payload = {
        "sender": {"name": EMAIL_FROM_NOME, "email": EMAIL_FROM_EMAIL},
        "to": [{"email": destinatario}],
        "subject": assunto,
        "htmlContent": corpo_html,
    }
    headers = {
        "accept": "application/json",
        "api-key": BREVO_API_KEY,
        "content-type": "application/json",
    }

    try:
        resposta = requests.post(BREVO_URL, json=payload, headers=headers, timeout=15)
        if resposta.status_code in (200, 201):
            return True
        print(f"[email_utils] Brevo devolveu erro {resposta.status_code}: {resposta.text}")
        return False
    except Exception as erro:
        print(f"[email_utils] Falha ao enviar email para {destinatario}: {erro}")
        return False


def enviar_confirmacao_marcacao(marcacao, servico, staff) -> bool:
    assunto = "Confirmação da tua marcação — Nature Derme"
    corpo = f"""
    <p>Olá {marcacao.cliente_nome},</p>
    <p>A tua marcação está confirmada:</p>
    <ul>
        <li><b>Serviço:</b> {servico.nome}</li>
        <li><b>Com:</b> {staff.nome}</li>
        <li><b>Data:</b> {marcacao.data.strftime('%d/%m/%Y')}</li>
        <li><b>Hora:</b> {marcacao.hora_inicio.strftime('%H:%M')}</li>
    </ul>
    <p>Até já!</p>
    """
    return enviar_email(marcacao.cliente_email, assunto, corpo)


def enviar_lembrete_marcacao(marcacao, servico, staff) -> bool:
    assunto = "Lembrete: a tua marcação é já amanhã — Nature Derme"
    corpo = f"""
    <p>Olá {marcacao.cliente_nome},</p>
    <p>Só a lembrar que tens marcação em breve:</p>
    <ul>
        <li><b>Serviço:</b> {servico.nome}</li>
        <li><b>Com:</b> {staff.nome}</li>
        <li><b>Data:</b> {marcacao.data.strftime('%d/%m/%Y')}</li>
        <li><b>Hora:</b> {marcacao.hora_inicio.strftime('%H:%M')}</li>
    </ul>
    <p>Até já!</p>
    """
    return enviar_email(marcacao.cliente_email, assunto, corpo)
