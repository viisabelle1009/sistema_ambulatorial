from fastapi import FastAPI
from routes import pacientes, especialidades,medicos, perfis, usuarios, consultas, exames, tipos_exame, agenda_medica, altas, agendamentos, login

app = FastAPI(title="API Ambulatorial")

app.include_router(pacientes.router)
app.include_router(especialidades.router)
app.include_router(medicos.router)
app.include_router(perfis.router)
app.include_router(usuarios.router)
app.include_router(consultas.router)
app.include_router(exames.router)
app.include_router(tipos_exame.router)
app.include_router(agenda_medica.router)
app.include_router(altas.router)
app.include_router(agendamentos.router)
app.include_router(login.router)

@app.get("/")
def home():
    return {"status": "online"}
