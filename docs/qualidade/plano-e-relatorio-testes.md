# Plano estratégico de testes e relatório de qualidade — NEXA

> **DOC-016** · Este arquivo define o plano reproduzível e o formato de registro de evidências. Nenhum resultado é declarado aprovado sem execução registrada. O preenchimento do relatório de execução exige acesso ao ambiente integrado e aos responsáveis pelas respectivas squads.

## 1. Objetivo e escopo

Validar os fluxos críticos do NEXA nas camadas de banco, back-end e front-end, incluindo autenticação, RBAC, isolamento de dados, diário, frequência, avaliação, diagnóstico, comunicação confidencial, relatórios e integridade de dados.

## 2. Estratégia por camada

| Camada | Escopo | Ferramenta / comando | Referência |
|---|---|---|---|
| Banco | Schema, migrations, constraints, views, seeds, backup e anonimização | `npm run db:validate`, `npm run db:verify` | DB-010, DB-048 a DB-050 |
| Back-end | Regras, schemas, autenticação, autorização, serviços e rotas | `cd backend && python -m pytest -v` | BE-020, BE-030, BE-040, BE-050 |
| Front-end | Build, lint e verificações de fluxos implementadas no pacote | `npm run lint`, `npm run build`, `npm test` em `frontend/` | FE-030, FE-050 |
| Integração | Fluxos completos entre interface, API e banco | Roteiro manual + ambiente integrado | FE-050 / BE-050 / DB-050 |

**Limitação conhecida:** o script `frontend/package.json` aponta `test` para `scripts/verify-e2e-flows.js`. Não se deve descrevê-lo como execução real do Playwright sem confirmar a implementação e a configuração do runner.

## 3. Pré-condições

- Ambiente de teste separado de produção.
- Banco preparado com migrations e dados sintéticos.
- Contas de teste para ADMIN, COORDINATOR, TEACHER e STUDENT.
- Segredos de teste exclusivos e sem dados pessoais reais.
- Versões de Node, Python, dependências e commit registradas.
- Logs disponíveis sem expor credenciais, tokens ou informações sensíveis.

## 4. Matriz de casos de teste

| ID | Cenário | Tipo | Resultado esperado | Evidência |
|---|---|---|---|---|
| QA-01 | Login com credenciais válidas | Positivo | Sessão iniciada e token emitido | A preencher |
| QA-02 | Login com senha incorreta | Negativo | Acesso negado sem revelar credenciais | A preencher |
| QA-03 | Acessar rota privada sem token | Segurança | HTTP 401 | A preencher |
| QA-04 | Estudante tentar acessar função exclusiva de docente | Segurança | HTTP 403 | A preencher |
| QA-05 | Estudante consultar registro de outro estudante (IDOR) | Segurança | Acesso negado ou recurso não exposto | A preencher |
| QA-06 | Docente consultar turma não atribuída | Segurança | Acesso negado | A preencher |
| QA-07 | Renovar sessão e reutilizar refresh token antigo | Segurança | Rotação/revogação aplicada | A preencher |
| QA-08 | Registrar chamada com lista válida | Positivo | Frequência persistida e total atualizado | A preencher |
| QA-09 | Enviar nota fora dos limites aceitos | Negativo | Validação rejeita a entrada | A preencher |
| QA-10 | Registrar avaliação prática com rubrica válida | Positivo | Avaliação associada ao estudante e tarefa | A preencher |
| QA-11 | Consultar tarefas pendentes do próprio aluno | Positivo | Somente dados do aluno autenticado | A preencher |
| QA-12 | Abrir pedido confidencial de apoio | Positivo | Pedido criado com escopo restrito | A preencher |
| QA-13 | Usuário sem permissão tentar ler pedido confidencial | Segurança | Acesso negado | A preencher |
| QA-14 | Exportar relatório autorizado | Positivo | Arquivo/JSON coerente com filtros | A preencher |
| QA-15 | Executar migrations em banco limpo | Integridade | Estrutura criada sem erro | A preencher |
| QA-16 | Gerar e restaurar backup de teste | Recuperação | Checksum e integridade confirmados | A preencher |

## 5. Execução reproduzível

### Banco de dados

Na raiz do repositório:

```bash
npm run db:up
npm run db:generate
npm run db:migrate
npm run db:seed
npm run db:check
npm run db:verify
npm run db:validate
```

### Back-end

```bash
cd backend
python -m venv .venv
# Ative o ambiente virtual
pip install -r requirements.txt
python -m pytest -v
```

### Front-end

```bash
cd frontend
npm install
npm run lint
npm run build
npm test
```

### API e integração

Com a API e o front-end em execução:
1. Consulte `/health`, `/docs` e `/openapi.json`.
2. Execute os cenários QA-01 a QA-14 com contas de teste.
3. Registre método, endpoint, papel, resultado esperado, resultado observado e evidência sem dados pessoais.
4. Repita os fluxos críticos após alterações.

## 6. Relatório de execução — preencher após os testes

| Campo | Registro |
|---|---|
| Data e horário | Pendente |
| Commit / branch | Pendente |
| Ambiente / sistema operacional | Pendente |
| Versões Node / Python / Docker | Pendente |
| Banco e versão | Pendente |
| Responsável pela execução | Pendente |
| Resultado back-end | Não executado nesta documentação |
| Resultado front-end | Não executado nesta documentação |
| Resultado banco | Não executado nesta documentação |
| Resultado integração / E2E | Não executado nesta documentação |
| Falhas encontradas e issues abertas | Pendente |
| Evidências (logs/relatórios sem dados sensíveis) | Pendente |

## 7. Critérios de aceite da qualidade

- Todos os testes críticos executados no ambiente acordado.
- Falhas bloqueadoras corrigidas ou formalmente aceitas pelo responsável.
- Testes de autorização e isolamento aprovados.
- Backup restaurado em ambiente de teste e integridade verificada.
- Evidências anexadas ou vinculadas ao relatório.
- Revisão conjunta das squads de banco, back-end e front-end.

## 8. Rastreabilidade

- [Requisitos funcionais e não funcionais](../academico/requisitos.md)
- [OpenAPI](../api/openapi.json)
- [Backup e restore DB-048](../../BancoNexa/48-rotina-backup-restore-pg-dump.md)
- [Anonimização DB-049](../../BancoNexa/49-politicas-retencao-anonimizacao-lgpd.md)
- [Validação final do banco DB-050](../../BancoNexa/50-dicionario-dados-validacao-final.md)
