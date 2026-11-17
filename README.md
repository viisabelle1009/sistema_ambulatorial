# Sistema Ambulatorial (SGA)

Sistema de Gestão Ambulatorial desenvolvido para organizar o fluxo de atendimento médico, com foco em consistência de dados, rastreabilidade e suporte à decisão.

## 🚀 Status do Projeto (65% Concluído)

*   **Infraestrutura (100%):** Servidor Linux (Ubuntu) configurado com usuário de sistema (`app_ambulatorio`), permissões rígidas (`770`), isolamento de ambiente virtual Python (venv) e acesso via SSH.
*   **Banco de Dados (100%):** Modelagem relacional completa com 19 tabelas no MySQL, incluindo views, chaves estrangeiras e índices.
*   **API - CRUD (100%):** 38 rotas implementadas com FastAPI e documentação automática via Swagger (`/docs`). O código está modularizado em rotas separadas (`routes/`) e schemas de validação (`schemas.py`).
*   **Regras de Negócio (10%):** Início da implementação das validações complexas (controle de duplicidade e faltas).
*   **Frontend (0%):** Protótipo visual gerado via IA, aguardando integração com a API.

## 🛠️ Tecnologias Utilizadas

*   **Backend:** Python 3.14, FastAPI, Uvicorn, Pydantic
*   **Banco de Dados:** MySQL 8.4
*   **Infraestrutura:** Linux (Ubuntu Server), VirtualBox, Systemd, SSH
*   **Versionamento:** Git e GitHub
*   **Futuro:** Frontend (HTML/CSS/Bootstrap) e Power BI para análise de dados.

## 🏗️ Arquitetura

O projeto segue a separação de responsabilidades:
1.  **Banco de Dados (MySQL):** Persistência e integridade.
2.  **API (FastAPI):** Regras de negócio, validações e comunicação com o banco.
3.  **Frontend (HTML/CSS/JS):** Interface do usuário (em desenvolvimento).

## 📂 Estrutura de Pastas (Backend)

```text
/api
├── main.py           # Ponto de entrada da API (Uvicorn)
├── database.py       # Configuração de conexão com o MySQL
├── schemas.py        # Modelos de validação (Pydantic)
├── routes/           # Rotas separadas por domínio (pacientes, médicos, etc.)
├── .env              # Variáveis de ambiente (ignorado no Git)
└── venv/             # Ambiente virtual Python (ignorado no Git)
📋 Regras de Negócio (Em Implementação)
As regras abaixo estão documentadas no escopo e serão implementadas na API:

Fluxo Inicial: O primeiro agendamento deve ser obrigatoriamente do tipo consulta.

Duplicidade: Impedir dois agendamentos no mesmo horário e mais de uma consulta na mesma especialidade no mesmo dia.

Controle de Faltas: Bloqueio automático de 3 meses após 3 faltas consecutivas.

Cancelamento Tardio: Cancelamentos com menos de 24h de antecedência são registrados para análise.

Auditoria: Registro de todas as ações dos usuários na tabela log_acoes.

🚀 Próximos Passos
Implementar as regras de negócio no POST /agendamentos.

Configurar o Systemd para a API rodar em background.

Integrar o frontend gerado à API.

Configurar Nginx e HTTPS.

Desenvolver dashboards no Power BI.

👩‍💻 Autora
Vitória Isabelle

LinkedIn

GitHub

Projeto acadêmico e de portfólio. Uso permitido com devidos créditos à autora.
