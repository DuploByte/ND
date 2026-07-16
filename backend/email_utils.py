"""
Envio de emails — confirmação de marcação e lembretes.

As credenciais SMTP NUNCA vão no código. Ficam num ficheiro .env
(que está no .gitignore, não é versionado) com este formato:

    SMTP_HOST=smtp.office365.com
    SMTP_PORT=587
    SMTP_USER=agenda@naturederme.pt
    SMTP_PASSWORD=a_tua_password_ou_app_password
    EMAIL_FROM=Nature Derme <agenda@naturederme.pt>

Já deves estar à vontade com isto do SPF/DKIM/DMARC que fazes no trabalho —
aqui é só o lado de "enviar", o domínio é que precisa de ter esses registos
certos para os emails não caírem em spam.
"""

import os
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart

from dotenv import load_dotenv

load_dotenv()

SMTP_HOST = os.getenv("SMTP_HOST")
SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
SMTP_USER = os.getenv("SMTP_USER")
SMTP_PASSWORD = os.getenv("SMTP_PASSWORD")
EMAIL_FROM = os.getenv("EMAIL_FROM", SMTP_USER)


def enviar_email(destinatario: str, assunto: str, corpo_html: str) -> bool:
    """
    Envia um email. Devolve True se enviou, False se falhou
    (nunca levanta exceção — um email falhado não deve derrubar a API).
    """
    if not SMTP_HOST or not SMTP_USER or not SMTP_PASSWORD:
        print("[email_utils] SMTP não configurado (falta .env) — email não enviado.")
        return False

    msg = MIMEMultipart("alternative")
    msg["Subject"] = assunto
    msg["From"] = EMAIL_FROM
    msg["To"] = destinatario
    msg.attach(MIMEText(corpo_html, "html"))

    try:
        with smtplib.SMTP(SMTP_HOST, SMTP_PORT) as servidor:
            servidor.starttls()
            servidor.login(SMTP_USER, SMTP_PASSWORD)
            servidor.sendmail(EMAIL_FROM, destinatario, msg.as_string())
        return True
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
