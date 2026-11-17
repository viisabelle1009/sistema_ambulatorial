from fastapi import APIRouter
from database import conectar
from schemas import EspecialidadeCreate

router = APIRouter()

@router.get("/especialidades")
def listar_especialidades():
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_especialidade, nome, permite_sexo, idade_minima, idade_maxima FROM especialidades")
    resultados = cursor.fetchall()
    especialidades = []
    for linha in resultados:
        especialidades.append({
            "id": linha[0],
            "nome": linha[1],
            "permite_sexo": linha[2],
            "idade_minima": linha[3],
            "idade_maxima": linha[4]
        })
    cursor.close()
    conexao.close()
    return {"total": len(especialidades), "especialidades": especialidades}

@router.post("/especialidades")
def criar_especialidade(esp: EspecialidadeCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "INSERT INTO especialidades (nome, permite_sexo, idade_minima, idade_maxima) VALUES (%s, %s, %s, %s)"
        valores = (esp.nome, esp.permite_sexo, esp.idade_minima, esp.idade_maxima)
        cursor.execute(sql, valores)
        conexao.commit()
        return {"mensagem": "Especialidade criada!", "id": cursor.lastrowid}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.put("/especialidades/{id}")
def atualizar_especialidade(id: int, esp: EspecialidadeCreate):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        sql = "UPDATE especialidades SET nome=%s, permite_sexo=%s, idade_minima=%s, idade_maxima=%s WHERE id_especialidade=%s"
        valores = (esp.nome, esp.permite_sexo, esp.idade_minima, esp.idade_maxima, id)
        cursor.execute(sql, valores)
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Especialidade não encontrada"}
        return {"mensagem": f"Especialidade {id} atualizada!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()

@router.delete("/especialidades/{id}")
def deletar_especialidade(id: int):
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("DELETE FROM especialidades WHERE id_especialidade = %s", (id,))
        conexao.commit()
        if cursor.rowcount == 0:
            return {"erro": "Especialidade não encontrada"}
        return {"mensagem": f"Especialidade {id} deletada!"}
    except Exception as e:
        conexao.rollback()
        return {"erro": str(e)}
    finally:
        cursor.close()
        conexao.close()
