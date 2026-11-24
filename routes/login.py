from fastapi import APIRouter, HTTPException, Depends
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from database import conectar
from auth import verificar_senha, criar_token_jwt, SECRET_KEY, ALGORITHM
from jose import JWTError, jwt

router = APIRouter()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="login")

@router.post("/login")
def login(form_data: OAuth2PasswordRequestForm = Depends()):
    conexao = conectar()
    cursor = conexao.cursor()
    cursor.execute("SELECT id_usuario, nome, email, senha_hash FROM usuarios WHERE email = %s", (form_data.username,))
    usuario = cursor.fetchone()
    cursor.close()
    conexao.close()
    
    if not usuario or not verificar_senha(form_data.password, usuario[3]):
        raise HTTPException(status_code=401, detail="Email ou senha incorretos")
    
    token = criar_token_jwt({"sub": usuario[2]})
    return {"access_token": token, "token_type": "bearer"}

def obter_usuario_atual(token: str = Depends(oauth2_scheme)):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        email: str = payload.get("sub")
        if email is None:
            raise HTTPException(status_code=401, detail="Token inválido")
        return email
    except JWTError:
        raise HTTPException(status_code=401, detail="Token inválido")
