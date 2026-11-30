# Especificação da API REST — NEXA

> **DOC-013** · Referência derivada do schema OpenAPI versionado em [openapi.json](./openapi.json). O arquivo JSON é a fonte detalhada de parâmetros, schemas, corpos e respostas. Esta página organiza os recursos e orienta a consulta; confirme a versão do schema após cada alteração de rota.

## 1. Acesso à documentação

Com a API iniciada localmente:
- Swagger UI: `http://127.0.0.1:8000/docs`
- ReDoc: `http://127.0.0.1:8000/redoc`
- OpenAPI JSON: `http://127.0.0.1:8000/openapi.json`

Versão exportada no repositório: [openapi.json](./openapi.json) (OpenAPI 3.1.0).

## 2. Convenções

- Prefixo principal: `/api/v1`.
- Formato de dados: JSON, salvo quando a operação indicar outro formato.
- Identificadores de recursos aparecem como parâmetros de caminho, por exemplo `{class_id}`.
- Rotas protegidas usam o esquema bearer documentado no OpenAPI.
- O endpoint `GET /health` é o health check e não pertence ao prefixo versionado.

## 3. Recursos documentados

O schema exportado contém **69 operações** agrupadas nos seguintes domínios:

| Domínio | Recursos principais |
|---|---|
| Health | `GET /health` |
| Auth | `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/me` |
| Academic | `/courses`, `/classes`, `/subjects`, `/modules`, `/competencies`, `/enrollments`, `/teacher-assignments` |
| Diary | `/lessons`, frequência, avaliações, notas e médias |
| PracticalTasks | atividades práticas, rubricas, avaliações e tarefas pendentes |
| Diagnostics | formulários e respostas de autoavaliação, execução e consulta de diagnósticos |
| Dashboard | painéis docente e estudante, ficha 360°, alertas e histórico |
| Communication | avisos, pedidos de ajuda, mensagens e observações pedagógicas |
| Gamification | consulta de badges e progresso |
| Reports | auditoria e exportação de relatórios |

A lista completa de métodos e caminhos está no arquivo JSON. Não crie uma rota no front-end sem conferir o contrato correspondente.

## 4. Autenticação

- Cadastro e login são operações públicas conforme o schema.
- O login retorna o token de acesso e define o cookie de renovação conforme a configuração do back-end.
- Rotas protegidas exigem `Authorization: Bearer <access_token>`.
- O refresh usa o cookie HttpOnly e o endpoint `POST /api/v1/auth/refresh`.
- O logout encerra a sessão e invalida o refresh token conforme a implementação.

Nunca coloque tokens em query strings, logs, capturas de tela ou repositórios.

## 5. Códigos HTTP

| Código | Uso esperado |
|---|---|
| 200 | Consulta ou operação concluída. |
| 201 | Recurso criado. |
| 204 | Operação concluída sem corpo de resposta. |
| 400 | Requisição inválida conforme regra de negócio. |
| 401 | Ausência de autenticação válida. |
| 403 | Usuário autenticado sem permissão para a operação. |
| 404 | Recurso não encontrado ou não acessível no escopo permitido. |
| 409 | Conflito com estado ou unicidade do recurso. |
| 422 | Falha de validação de parâmetros ou corpo, conforme FastAPI/Pydantic. |
| 500 | Erro interno não esperado. |

Os códigos efetivamente definidos por cada operação devem ser conferidos em `responses` no schema OpenAPI; a tabela acima é uma referência de interpretação, não a garantia de que todos aparecem em todas as rotas.

## 6. Matriz de autorização RBAC

O schema identifica as rotas protegidas com bearer authentication, mas não expressa por si só todas as regras de papel e escopo de dados. A matriz abaixo é uma orientação funcional a validar contra as dependências de autorização do back-end.

| Domínio | ADMIN | COORDINATOR | TEACHER | STUDENT |
|---|---|---|---|---|
| Administração e auditoria | Total | Conforme permissão | Não | Não |
| Gestão de cursos/turmas | Total | Gestão acadêmica | Consulta/escopo atribuído | Consulta própria |
| Diário e avaliações | Total | Supervisão | Turmas atribuídas | Consulta própria |
| Autoavaliação | Supervisão | Consulta autorizada | Acompanha turma | Envia e consulta própria |
| Pedidos de ajuda | Administração restrita | Atendimento autorizado | Atendimento autorizado | Próprios pedidos |
| Observações pedagógicas | Acesso auditado | Escopo autorizado | Escopo autorizado | Não |
| Relatórios | Total | Relatórios acadêmicos | Escopo atribuído | Próprio desempenho |

A autorização deve ser aplicada no servidor. O front-end não é mecanismo de segurança.

## 7. Como atualizar a especificação

1. Altere a rota, schema ou dependência no back-end.
2. Execute os testes relacionados.
3. Gere o schema a partir da aplicação FastAPI e compare com `docs/api/openapi.json`.
4. Atualize esta página se houver novos recursos ou mudança de autenticação.
5. Revise exemplos, respostas e matriz RBAC com as squads de front-end e back-end.

## Referências

- [Aplicação FastAPI](../../backend/app/main.py)
- [Configuração OpenAPI](../../backend/app/core/openapi.py)
- [Testes de documentação](../../backend/tests/test_openapi_docs.py)
- [Back-end README](../../backend/README.md)
