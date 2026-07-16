"""
Ponto de entrada da API (equivalente ao teu main.dart, mas para o backend).
Corre com: uvicorn main:app --reload
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import criar_tabelas
from routes import admin, booking
from scheduler import iniciar_scheduler

app = FastAPI(title="ND - Agenda Eletrónica", version="0.1.0")

# CORS: permite que a app Flutter (cliente) e a app admin façam pedidos à API
# a partir de qualquer origem. Em produção convém restringir isto.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def startup():
    """Corre uma vez quando a API arranca — garante que as tabelas existem."""
    criar_tabelas()
    iniciar_scheduler()


@app.get("/")
def raiz():
    """Rota simples para confirmar que a API está viva."""
    return {"status": "ok", "app": "ND"}


app.include_router(admin.router, prefix="/admin", tags=["admin"])
app.include_router(booking.router, prefix="/booking", tags=["booking"])