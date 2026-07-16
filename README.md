# ND
Nature Derme Calendar

Agenda eletrónica para a Nature Derme — staff geria marcações no PC, clientes marcam pelo telemóvel.

## Estrutura

```
ND/
├── backend/          # API (FastAPI)
│   ├── main.py        # ponto de entrada
│   ├── models.py       # tabelas da base de dados
│   ├── database.py     # ligação à BD (SQLite)
│   ├── schemas.py      # validação de dados de entrada/saída
│   ├── routes/
│   │   └── admin.py    # CRUD de staff, serviços, horários, marcações
│   ├── scheduler.py     # lembretes automáticos (por implementar)
│   └── email_utils.py   # envio de emails (por implementar)
├── admin_app/         # app desktop (Python) para gestão no PC
└── client_app/        # app Flutter para os clientes marcarem
```

## Correr o backend

```bash
cd backend
pip install -r ../requirements.txt
python -m uvicorn main:app --reload
```

Depois abre `http://localhost:8000/docs` para veres e testares todas as rotas.

## Nota importante

O ficheiro `nd.db` (base de dados) **não deve ir para o git** — contém dados
reais de clientes. Já está no `.gitignore`. Se já tiveres commitado o `nd.db`
antes, corre isto uma vez para o remover do histórico sem apagar o ficheiro local:

```bash
git rm --cached backend/nd.db
git commit -m "Remove nd.db do controlo de versão"
```
