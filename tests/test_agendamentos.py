from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_primeiro_agendamento():
    payload = {
        "id_paciente": 99, 
        "tipo": "exame",
        "id_tipo_exame": 1,
        "id_pedido_exame": 1,
        "data_hora": "2026-12-10T08:00:00",
        "retorno": False
    }
    
    response = client.post("/agendamentos", json=payload)
    
    assert response.status_code in [400, 401]