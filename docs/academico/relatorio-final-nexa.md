# Relatório final consolidado — Projeto NEXA

> **DOC-020 · Versão de trabalho.** Este documento consolida a documentação técnica disponível no repositório. Não declara o projeto 100% validado: os resultados de testes, a matriz individual dos 170 cards e a aprovação final precisam ser confirmados pelos responsáveis das squads.

## 1. Resumo executivo

O NEXA é uma plataforma de monitoramento e acompanhamento acadêmico voltada à educação profissional. Seu objetivo é centralizar informações de estudantes, cursos, turmas, disciplinas, frequência, avaliações e atividades práticas, oferecendo visões adequadas a estudantes, professores e coordenação.

A solução busca apoiar o acompanhamento contínuo do desenvolvimento acadêmico e de competências práticas. Seus recursos incluem diário eletrônico, portal do estudante, indicadores de desempenho, diagnóstico explicável, comunicação e governança de dados.

## 2. Objetivos e público-alvo

- **Estudantes:** consultar notas, frequência, tarefas, autoavaliação e solicitar apoio.
- **Professores:** registrar aulas, frequência e avaliações; acompanhar turmas e estudantes.
- **Coordenação:** acompanhar indicadores acadêmicos e apoiar a gestão.
- **Administração:** gerenciar acessos, configurações e auditoria.

## 3. Arquitetura e tecnologias identificadas

| Camada | Tecnologias | Responsabilidade |
|---|---|---|
| Front-end | React 19, JavaScript/JSX, Vite 8, Tailwind CSS 4 | Interface e navegação por perfil. |
| Back-end | Python 3.12+, FastAPI, Uvicorn, Pydantic 2, SQLAlchemy 2 | API REST, validação, autenticação e regras de negócio. |
| Banco | PostgreSQL 16, SQL, Prisma e migrations | Persistência, integridade e consultas analíticas. |
| Qualidade | Pytest, HTTPX, Oxlint, scripts de validação | Testes e verificações por camada. |
| Infraestrutura | Docker Compose | Execução local do banco. |

**Nota de consistência:** algumas issues antigas descrevem Node.js/Fastify/Zod como back-end. O código atual documentado em `backend/app/main.py` utiliza Python/FastAPI. A stack deste relatório prioriza os arquivos efetivamente presentes no repositório.

## 4. Módulos funcionais

1. Gestão acadêmica: cursos, turmas, disciplinas, módulos, competências e matrículas.
2. Diário eletrônico: aulas, frequência, avaliações e notas.
3. Atividades práticas: tarefas, rubricas, entregas e avaliações.
4. Acompanhamento: dashboard, indicadores, alertas e ficha 360°.
5. Portal do estudante: desempenho, pendências, autoavaliação e conquistas.
6. Comunicação: avisos, pedidos de apoio e observações pedagógicas restritas.
7. Governança: autenticação, RBAC, auditoria, retenção e anonimização.

## 5. Documentos de referência DOC-001 a DOC-019

| ID | Entregável | Documento / referência |
|---|---|---|
| DOC-001 | Visão do produto | [visao-produto.md](./visao-produto.md) |
| DOC-002 | Requisitos funcionais e não funcionais | [requisitos.md](./requisitos.md) |
| DOC-003 | Personas e jornadas | [personas-jornadas.md](../design/personas-jornadas.md) |
| DOC-004 | Histórias de usuário | [historias-usuario.md](./historias-usuario.md) |
| DOC-005 | Casos de uso | [diagrama-caso-de-uso.md](../../Diagrama_caso_de_uso/diagrama-caso-de-uso.md) |
| DOC-006 | Diagramas de atividades | [atividades.md](../diagramas/atividades.md) |
| DOC-007 | Arquitetura C4 | [arquitetura-c4.md](../diagramas/arquitetura-c4.md) |
| DOC-008 | DER | [der-oficial.md](../banco/der-oficial.md) |
| DOC-009 | Dicionário de dados | [dicionario-dados.md](../banco/dicionario-dados.md) |
| DOC-010 | Instalação e configuração local | [setup-local.md](../infra/setup-local.md) |
| DOC-011 | README principal | [README.md](../../README.md) |
| DOC-012 | Variáveis de ambiente | [guia-variaveis-ambiente.md](../infra/guia-variaveis-ambiente.md) |
| DOC-013 | API REST / OpenAPI | [especificacao-api-openapi.md](../api/especificacao-api-openapi.md) |
| DOC-014 | Manual do professor | [manual-professor.md](../manuais/manual-professor.md) |
| DOC-015 | Manual do aluno | [manual-aluno.md](../manuais/manual-aluno.md) |
| DOC-016 | Plano e relatório de testes | [plano-e-relatorio-testes.md](../qualidade/plano-e-relatorio-testes.md) |
| DOC-017 | Segurança, LGPD e backup | [seguranca-lgpd-backup.md](../governanca/seguranca-lgpd-backup.md) |
| DOC-018 | ADRs e deploy | [adrs-e-deploy.md](../arquitetura/adrs-e-deploy.md) |
| DOC-019 | Roteiro da banca | [roteiro-banca-final.md](../apresentacao/roteiro-banca-final.md) |

## 6. Rastreabilidade do backlog de 170 cards

O backlog global é dividido em quatro grupos:

| Grupo | Faixa lógica | Quantidade | Fonte de rastreabilidade |
|---|---|---:|---|
| Front-end | FE-001 a FE-050 | 50 | [Backlog Front-end](../backlog/03-front-end.md) |
| Back-end | BE-001 a BE-050 | 50 | [Backlog Back-end](../backlog/02-back-end.md) |
| Banco de dados | DB-001 a DB-050 | 50 | [Backlog Banco de Dados](../backlog/01-banco-de-dados.md) |
| Documentação | DOC-001 a DOC-020 | 20 | [Backlog de Documentação](../backlog/04-documentacao.md) |
| **Total** |  | **170** |  |

A tabela acima representa a estrutura planejada do backlog, não a comprovação individual de conclusão. Para fechar a rastreabilidade, a equipe deve associar cada card ao commit/PR, evidência de teste e responsável, registrando o estado real.

### Matriz de validação individual

| Faixa | Itens | Evidência necessária | Situação |
|---|---:|---|---|
| FE-001 a FE-050 | 50 | Issue, PR/commit, validação de interface e teste | Pendente de consolidação |
| BE-001 a BE-050 | 50 | Issue, PR/commit, testes unitários/integração e contrato API | Pendente de consolidação |
| DB-001 a DB-050 | 50 | Issue, migration, validação de integridade e backup/restore | Pendente de consolidação |
| DOC-001 a DOC-020 | 20 | Issue, arquivo documental e revisão | Parcial; conferir status individual |

## 7. Qualidade e resultados

Os comandos de verificação documentados estão em [Plano estratégico de testes](../qualidade/plano-e-relatorio-testes.md). Até que as execuções sejam registradas com data, commit, ambiente, responsável e logs, não há base para declarar aprovação integral dos testes.

Campos obrigatórios para o fechamento:
- Resultado dos testes do back-end.
- Resultado de lint/build/testes do front-end.
- Resultado das validações do banco.
- Resultado de integração e cenários E2E.
- Falhas abertas, correções e evidências de reteste.

## 8. Segurança e privacidade

O projeto documenta autenticação JWT, refresh cookie HttpOnly, papéis de acesso, auditoria, anonimização e rotinas de backup. Consulte [DOC-017](../governanca/seguranca-lgpd-backup.md), [DB-048](../../BancoNexa/48-rotina-backup-restore-pg-dump.md) e [DB-049](../../BancoNexa/49-politicas-retencao-anonimizacao-lgpd.md).

A documentação técnica não substitui revisão jurídica nem comprova conformidade plena com a LGPD. Bases legais, avisos, papéis de controlador/operador, prazos de retenção e processo de incidentes precisam de aprovação institucional.

## 9. Limitações e melhorias futuras

- Validar integração completa entre front-end, API e banco em ambiente controlado.
- Automatizar e evidenciar testes de ponta a ponta reais.
- Revisar a sincronização entre SQLAlchemy, Prisma e migrations.
- Validar acessibilidade e usabilidade com usuários representativos.
- Aprovar e testar RPO/RTO e processo de recuperação.
- Consolidar matriz de rastreabilidade card a card com evidências.
- Realizar revisão de segurança e privacidade antes de uso com dados reais.

## 10. Checklist de encerramento

- [ ] Todos os documentos DOC-001 a DOC-019 revisados e aprovados.
- [ ] Os 170 cards vinculados a evidências individuais.
- [ ] Testes de banco, back-end, front-end e integração executados.
- [ ] Falhas críticas corrigidas ou formalmente aceitas.
- [ ] Backup restaurado em ambiente de teste.
- [ ] RPO/RTO aprovados e demonstrados.
- [ ] Segurança, privacidade e retenção aprovadas pela instituição.
- [ ] Apresentação ensaiada e demonstração validada.
- [ ] Relatório final revisado pela equipe e pelo orientador.

**Conclusão:** o NEXA possui uma estrutura documental e técnica organizada para apoiar o acompanhamento acadêmico. A conclusão formal do projeto depende da validação das funcionalidades, da execução dos testes e da aprovação das evidências pelas equipes responsáveis.
