import os
import sys
import pytest
from fastapi.testclient import TestClient

sys.path.insert(0, os.path.abspath(os.path.dirname(__file__))) 

from main import app

@pytest.fixture
def cliente():
    return TestClient(app)

@pytest.fixture
def cabecalho_login(cliente):
    if not os.getenv("TEST_USER_EMAIL"):
        pytest.skip("sem usuário de teste configurado (ambiente sem banco)") 
    resposta = cliente.post("/login", data={"username": os.getenv("TEST_USER_EMAIL"), "password": os.getenv("TEST_USER_PASSWORD")})
    assert resposta.status_code == 200
    return {"Authorization": f"Bearer {resposta.json()['access_token']}"}   
