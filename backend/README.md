# Back-end — NEXA

API responsável por disponibilizar os serviços e regras de negócio do NEXA. Concentra operações de autenticação, gestão acadêmica, diário de classe, atividades práticas, acompanhamento de desempenho e comunicação.

## Tecnologias

- **Python 3.12+**
- **FastAPI** — criação dos endpoints REST.
- **Uvicorn** — servidor ASGI.
- **Pydantic 2** — validação e serialização de dados.
- **SQLAlchemy 2** — mapeamento e acesso ao banco de dados.
- **PyJWT e Bcrypt** — tokens e hash de senhas.
- **Cryptography** — recursos criptográficos.
- **Loguru e ORJSON** — logging e respostas JSON.
- **Pytest e HTTPX** — testes automatizados.

As dependências estão em [requirements.txt](./requirements.txt).

## Estrutura de pastas

~~~text
backend/
├── app/
│   ├── core/           # Configurações, banco, segurança e exceções
│   ├── middlewares/    # Middlewares da aplicação
│   ├── models/         # Modelos SQLAlchemy
│   ├── repositories/   # Operações de persistência
│   ├── routers/        # Rotas e endpoints
│   ├── schemas/        # Schemas e validações Pydantic
│   ├── services/       # Regras de negócio
│   └── main.py         # Aplicação FastAPI
├── tests/              # Testes unitários e de integração
├── .env.example        # Exemplo de variáveis de ambiente
├── pytest.ini          # Configuração do Pytest
└── requirements.txt    # Dependências Python
~~~

## Principais módulos

- **Autenticação:** cadastro, login, renovação e encerramento de sessão.
- **Gestão acadêmica:** cursos, turmas, disciplinas, módulos, competências, matrículas e vínculos docentes.
- **Diário de classe:** registro de aulas, frequência e avaliações.
- **Atividades práticas:** tarefas, entregas e avaliações por critérios.
- **Acompanhamento:** dashboards, indicadores, alertas e relatórios.
- **Autoavaliação e diagnóstico:** formulários e comparação entre autoavaliação e avaliação docente.
- **Comunicação:** avisos, pedidos de ajuda e observações pedagógicas.
- **Governança:** logs de auditoria e recursos de segurança.

## Executar localmente

Entre na pasta backend:

~~~bash
cd backend
python -m venv .venv
~~~

Ative o ambiente virtual:

~~~powershell
# Windows PowerShell
.venv\Scripts\Activate.ps1
~~~

~~~bash
# Linux ou macOS
source .venv/bin/activate
~~~

Instale as dependências:

~~~bash
pip install -r requirements.txt
~~~

Crie o arquivo .env a partir do exemplo:

~~~powershell
# Windows PowerShell
Copy-Item .env.example .env
~~~

~~~bash
# Linux ou macOS
cp .env.example .env
~~~

Inicie a API a partir da pasta backend:

~~~bash
uvicorn app.main:app --reload
~~~

Servidor local: http://127.0.0.1:8000.

## Documentação da API

Com o servidor em execução:

- [Swagger UI](http://127.0.0.1:8000/docs)
- [ReDoc](http://127.0.0.1:8000/redoc)
- [OpenAPI JSON](http://127.0.0.1:8000/openapi.json)

A especificação é gerada pelo FastAPI a partir das rotas e schemas registrados na aplicação.

## Autenticação

As rotas de autenticação utilizam o prefixo /api/v1/auth:

| Método | Endpoint | Finalidade |
|---|---|---|
| POST | /api/v1/auth/register | Registrar usuário. |
| POST | /api/v1/auth/login | Autenticar e emitir tokens. |
| POST | /api/v1/auth/refresh | Renovar a sessão. |
| POST | /api/v1/auth/logout | Encerrar a sessão. |
| GET | /api/v1/auth/me | Consultar o usuário autenticado. |

O controle de acesso utiliza papéis (RBAC): ADMIN, COORDINATOR, TEACHER e STUDENT. A implementação utiliza JWT, refresh token em cookie HttpOnly e hash de senhas com Bcrypt.

## Banco de dados

A camada de persistência utiliza SQLAlchemy e lê a variável DATABASE_URL.

O arquivo backend/.env.example define SQLite como banco local padrão (sqlite:///./nexa.db). Para utilizar PostgreSQL, configure uma URL SQLAlchemy compatível no backend/.env e instale o driver Python correspondente. A instância PostgreSQL do projeto é configurada na raiz por meio do Docker Compose.

Consulte o [README do Banco de Dados](../BancoNexa/README.md).

## Testes

Com o ambiente virtual ativado e estando na pasta backend:

~~~bash
pytest
~~~

Os testes estão em tests/, incluindo autenticação, segurança, gestão acadêmica, frequência, avaliações, alertas, relatórios e comunicação.

## Variáveis de ambiente

| Variável | Finalidade |
|---|---|
| APP_NAME / APP_VERSION | Nome e versão da aplicação. |
| ENVIRONMENT / DEBUG | Ambiente e modo de depuração. |
| HOST / PORT | Endereço e porta do servidor. |
| DATABASE_URL | URL de conexão com o banco. |
| JWT_ACCESS_SECRET | Segredo do token de acesso. |
| JWT_REFRESH_SECRET | Segredo do refresh token. |
| BCRYPT_ROUNDS | Custo do hash de senha. |
| CORS_ORIGINS | Origens autorizadas para requisições. |

A lista completa está em [.env.example](./.env.example). Não utilize as chaves de exemplo em produção.

---
