# Back-end — NEXA

O back-end do NEXA disponibiliza a API responsável pela autenticação, validação de dados, regras de negócio e operações de persistência. Atende aos fluxos de gestão acadêmica, diário eletrônico, atividades práticas, acompanhamento de desempenho e comunicação.

## Tecnologias

| Tecnologia | Aplicação |
|---|---|
| Python 3.12+ | Linguagem da aplicação. |
| FastAPI | Construção da API REST. |
| Uvicorn | Servidor ASGI. |
| Pydantic 2 | Validação e serialização de dados. |
| SQLAlchemy 2 | Mapeamento objeto-relacional e persistência. |
| PyJWT | Emissão e validação de tokens JWT. |
| Bcrypt | Hash de senhas. |
| Cryptography | Recursos criptográficos. |
| Loguru e ORJSON | Logging e serialização JSON. |
| Pytest e HTTPX | Testes automatizados e cliente HTTP. |

As dependências estão declaradas em [requirements.txt](./requirements.txt).

## Organização interna

~~~text
backend/
├── app/
│   ├── core/           # Configuração, conexão com banco e segurança
│   ├── middlewares/    # Middlewares HTTP
│   ├── models/         # Modelos de persistência
│   ├── repositories/   # Acesso e operações de dados
│   ├── routers/        # Endpoints e agrupamento de rotas
│   ├── schemas/        # Contratos e validações Pydantic
│   ├── services/       # Regras e operações de negócio
│   └── main.py         # Inicialização e configuração da API
├── tests/              # Testes automatizados
├── .env.example        # Referência de configuração
├── pytest.ini          # Configuração dos testes
└── requirements.txt    # Dependências
~~~

## Domínios funcionais

- **Autenticação e autorização:** cadastro, login, renovação e encerramento de sessão, identidade do usuário e controle de acesso por papéis.
- **Gestão acadêmica:** cursos, turmas, disciplinas, módulos de aprendizagem, competências, matrículas e atribuições docentes.
- **Diário eletrônico:** aulas, registros de frequência e avaliações.
- **Atividades práticas:** tarefas, critérios, submissões e avaliações.
- **Desempenho e diagnóstico:** indicadores, alertas acadêmicos, autoavaliações e diagnósticos explicáveis.
- **Comunicação:** avisos, solicitações de apoio, mensagens e observações pedagógicas.
- **Governança:** auditoria e proteção de informações acadêmicas.

## Autenticação e controle de acesso

A API adota autenticação baseada em JWT e controle de acesso baseado em papéis (RBAC).

| Papel | Escopo funcional |
|---|---|
| `ADMIN` | Administração e governança do sistema. |
| `COORDINATOR` | Gestão acadêmica, acompanhamento e relatórios. |
| `TEACHER` | Diário eletrônico, atividades e acompanhamento das turmas atribuídas. |
| `STUDENT` | Consulta de desempenho, atividades, autoavaliação e solicitações de apoio. |

O fluxo de sessão utiliza token de acesso e refresh token em cookie HttpOnly. As senhas são armazenadas com hash Bcrypt.

## API

A API utiliza rotas versionadas sob o prefixo `/api/v1`. A especificação OpenAPI documenta contratos, parâmetros, respostas e mecanismos de autenticação.

- [Especificação OpenAPI do projeto](../docs/api/openapi.json)
- [Documentação interativa Swagger](http://localhost:8000/docs) — disponível quando a API está em execução.
- [Documentação ReDoc](http://localhost:8000/redoc) — disponível quando a API está em execução.

## Persistência

A camada de acesso a dados utiliza SQLAlchemy e a variável `DATABASE_URL`. O arquivo [.env.example](./.env.example) define SQLite como configuração local de referência. A estrutura relacional principal do projeto é documentada para PostgreSQL 16, com schema Prisma e migrations SQL.

A conexão efetiva depende da configuração do ambiente e do driver compatível com a URL utilizada.

Consulte a [documentação do Banco de Dados](../BancoNexa/README.md).

## Configurações de ambiente

| Variável | Finalidade |
|---|---|
| `APP_NAME`, `APP_VERSION` | Identificação da API. |
| `ENVIRONMENT`, `DEBUG` | Ambiente e modo de depuração. |
| `HOST`, `PORT` | Endereço e porta do servidor. |
| `DATABASE_URL` | Conexão com a persistência. |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | Assinatura dos tokens. |
| `JWT_ALGORITHM` | Algoritmo de assinatura JWT. |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Duração do token de acesso. |
| `REFRESH_TOKEN_EXPIRE_DAYS` | Duração do refresh token. |
| `REFRESH_COOKIE_*` | Parâmetros de segurança do cookie de renovação. |
| `BCRYPT_ROUNDS` | Custo computacional do hash de senha. |
| `CORS_ORIGINS` | Origens autorizadas. |

Os valores de exemplo são destinados ao desenvolvimento. Em produção, utilize segredos fortes e exclusivos, cookies seguros sob HTTPS, origens CORS restritas e rotação imediata de credenciais expostas.

## Testes e qualidade

Os testes automatizados estão organizados em `tests/` e utilizam Pytest, Pytest-Asyncio e HTTPX. A configuração está em [pytest.ini](./pytest.ini).

---
