"""
Ligação à base de dados (equivalente a inicializares o teu SQLite/Hive no Flutter,
mas aqui o SQLAlchemy trata da "sessão" de conversa com a BD por nós).
"""

import os

from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from models import Base

load_dotenv()

# Em produção (Render), DATABASE_URL vem das variáveis de ambiente e aponta
# para o Postgres (ex: Neon). Em desenvolvimento local, se não estiver definida,
# usamos SQLite como estava até agora — não precisas de mudar nada no teu PC.
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./nd.db")

# O Neon/Render às vezes dão o URL como "postgres://", mas o SQLAlchemy
# moderno espera "postgresql://" — corrigimos aqui para não teres de pensar nisso.
if DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = DATABASE_URL.replace("postgres://", "postgresql://", 1)

# connect_args só é preciso para SQLite (permite usar a mesma ligação em
# threads diferentes). Em Postgres não se aplica.
connect_args = {"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {}

engine = create_engine(DATABASE_URL, connect_args=connect_args)

# Fábrica de sessões — cada pedido à API abre a sua própria sessão
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def criar_tabelas():
    """Cria todas as tabelas na BD, caso ainda não existam."""
    Base.metadata.create_all(bind=engine)


def get_db():
    """
    Dependency do FastAPI: abre uma sessão de BD para o pedido
    e garante que fecha no final (mesmo se der erro).

    Uso nas rotas:
        @app.get("/staff")
        def listar_staff(db: Session = Depends(get_db)):
            ...
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()