from datetime import datetime, timedelta


def corpo(id_paciente):
    data_hora = (datetime.now() + timedelta(days=7)).replace(minute=0, second=0, microsecond=0).isoformat()
    return {"id_paciente": id_paciente, "tipo": "consulta", "id_medico": 1, "data_hora": data_hora, "retorno": False}


def test_sem_login_nao_agenda(cliente):
    resposta = cliente.post("/agendamentos", json=corpo(3))
    assert resposta.status_code == 401


def test_paciente_inexistente(cliente, cabecalho_login):
    resposta = cliente.post("/agendamentos", json=corpo(99), headers=cabecalho_login)
    assert resposta.status_code == 404
    assert resposta.json()["detail"] == "Paciente não encontrado."