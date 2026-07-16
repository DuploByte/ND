"""
Cliente da API — todas as chamadas HTTP ao backend ficam centralizadas aqui.
A UI (main.py, etc.) nunca fala diretamente com "requests"; chama estas funções.
"""

import requests

BASE_URL = "https://nd-bym6.onrender.com"


class APIError(Exception):
    """Erro genérico ao falar com a API (rede, ou a API devolveu um erro)."""
    pass


def _get(path: str, params: dict | None = None):
    try:
        r = requests.get(f"{BASE_URL}{path}", params=params, timeout=60)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.Timeout:
        raise APIError("O servidor está a demorar a responder (pode estar a 'acordar'). Tenta novamente.")
    except requests.exceptions.ConnectionError:
        raise APIError("Não foi possível ligar à API. Confirma que o backend está a correr.")
    except requests.exceptions.HTTPError:
        raise APIError(_extrair_erro(r))


def _post(path: str, dados: dict):
    try:
        r = requests.post(f"{BASE_URL}{path}", json=dados, timeout=60)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.Timeout:
        raise APIError("O servidor está a demorar a responder (pode estar a 'acordar'). Tenta novamente.")
    except requests.exceptions.ConnectionError:
        raise APIError("Não foi possível ligar à API. Confirma que o backend está a correr.")
    except requests.exceptions.HTTPError:
        raise APIError(_extrair_erro(r))


def _put(path: str, dados: dict):
    try:
        r = requests.put(f"{BASE_URL}{path}", json=dados, timeout=60)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.Timeout:
        raise APIError("O servidor está a demorar a responder (pode estar a 'acordar'). Tenta novamente.")
    except requests.exceptions.ConnectionError:
        raise APIError("Não foi possível ligar à API. Confirma que o backend está a correr.")
    except requests.exceptions.HTTPError:
        raise APIError(_extrair_erro(r))


def _delete(path: str, params: dict | None = None):
    try:
        r = requests.delete(f"{BASE_URL}{path}", params=params, timeout=60)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.Timeout:
        raise APIError("O servidor está a demorar a responder (pode estar a 'acordar'). Tenta novamente.")
    except requests.exceptions.ConnectionError:
        raise APIError("Não foi possível ligar à API. Confirma que o backend está a correr.")
    except requests.exceptions.HTTPError:
        raise APIError(_extrair_erro(r))


def _extrair_erro(response) -> str:
    try:
        return response.json().get("detail", "Erro desconhecido na API.")
    except Exception:
        return f"Erro na API (status {response.status_code})."


# ---------- Staff ----------

def listar_staff() -> list[dict]:
    return _get("/admin/staff")


def criar_staff(nome: str, email: str = "", telefone: str = "") -> dict:
    return _post("/admin/staff", {"nome": nome, "email": email, "telefone": telefone})


def atualizar_staff(staff_id: int, **campos) -> dict:
    return _put(f"/admin/staff/{staff_id}", campos)


def apagar_staff(staff_id: int) -> dict:
    return _delete(f"/admin/staff/{staff_id}")


# ---------- Serviços ----------

def listar_servicos() -> list[dict]:
    return _get("/admin/servicos")


def criar_servico(nome: str, duracao_minutos: int, preco: float | None = None) -> dict:
    return _post("/admin/servicos", {
        "nome": nome, "duracao_minutos": duracao_minutos, "preco": preco
    })


def atualizar_servico(servico_id: int, **campos) -> dict:
    return _put(f"/admin/servicos/{servico_id}", campos)


def apagar_servico(servico_id: int) -> dict:
    return _delete(f"/admin/servicos/{servico_id}")


# ---------- Associação staff <-> serviços ----------

def associar_staff_servico(staff_id: int, servico_id: int) -> dict:
    return _post("/admin/staff-servicos", {"staff_id": staff_id, "servico_id": servico_id})


def remover_staff_servico(staff_id: int, servico_id: int) -> dict:
    return _delete("/admin/staff-servicos", params={"staff_id": staff_id, "servico_id": servico_id})


# ---------- Horários ----------

def listar_horarios(staff_id: int) -> list[dict]:
    return _get(f"/admin/horarios/{staff_id}")


def criar_horario(staff_id: int, dia_semana: int, hora_inicio: str, hora_fim: str) -> dict:
    return _post("/admin/horarios", {
        "staff_id": staff_id,
        "dia_semana": dia_semana,
        "hora_inicio": hora_inicio,
        "hora_fim": hora_fim,
    })


def apagar_horario(horario_id: int) -> dict:
    return _delete(f"/admin/horarios/{horario_id}")


# ---------- Marcações ----------

def listar_marcacoes() -> list[dict]:
    return _get("/admin/marcacoes")


def cancelar_marcacao(marcacao_id: int) -> dict:
    return _delete(f"/admin/marcacoes/{marcacao_id}")
