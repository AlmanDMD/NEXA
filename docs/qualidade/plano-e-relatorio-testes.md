# 🧪 Plano Estratégico de Testes e Relatório de Qualidade — Sistema NEXA

> **ID do Card**: `DOC-016` | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 4 (S4)` | **Prioridade**: `P1` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-015` — Manual do Aluno](../manuais/manual-aluno.md) | ➡️ Próximo: [`DOC-017` — Segurança, LGPD e Backup](../governanca/seguranca-lgpd-backup.md)  
> **Desbloqueia**: `DOC-019`, `DOC-020`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Estratégia e Pirâmide de Testes por Camada](#1-estratégia-e-pirâmide-de-testes-por-camada)
2. [Inventário de Suítes Automatizadas no Repositório](#2-inventário-de-suítes-automatizadas-no-repositório)
3. [Matriz de Casos de Teste Críticos (Positivos, Negativos e Segurança RBAC/IDOR)](#3-matriz-de-casos-de-teste-críticos-positivos-negativos-e-segurança-rbacidOR)
4. [Roteiro Reproduzível de Execução dos Testes](#4-roteiro-reproduzível-de-execução-dos-testes)
5. [Checklist de Validação de Aceite e Evidências](#5-checklist-de-validação-de-aceite-e-evidências)

---

## 1. Estratégia e Pirâmide de Testes por Camada

O projeto **NEXA** aplica verificação automatizada em **3 camadas complementares**, garantindo desde a integridade relacional SQL até a jornada de ponta a ponta no navegador:

| Camada | Escopo / Cards de Origem | Ferramentas & Arquivos Reais |
|---|---|---|
| **Banco de Dados (`DB`)** | `DB-010` (sanidade Lote 1), `DB-019` (constraints), `DB-029` (triggers período fechado), `DB-047`..`DB-050` | `scripts/validate-db-001.js` .. `validate-db-050.js`, `prisma/check-connection.ts`, `prisma/verify-schema-integrity.ts`, `BancoNexa/sql/19_testes_violacao_constraints.sql` |
| **Back-end (`BE`)** | `BE-020` (acadêmico), `BE-030` (diário/médias/frequência), `BE-040` (performance `<200ms` e segurança Lote 4), `BE-050` (contrato OpenAPI) | **Pytest** + `httpx.AsyncClient` (`ASGITransport`): **44 arquivos** de teste totalizando **316 funções de teste** em `backend/tests/` |
| **Front-end (`FE`)** | `FE-030` (componentes de notas/frequência), `FE-050` (5 fluxos críticos E2E), lint estático | **Playwright** (`frontend/e2e/critical-flows.spec.js`), verificador estrutural (`frontend/scripts/verify-e2e-flows.js`) e **Oxlint** (`npm run lint`) |

---

## 2. Inventário de Suítes Automatizadas no Repositório

### 2.1. Back-end — Suíte Pytest (`44` arquivos · `316` funções de teste)

| Categoria | Arquivos de Teste em `backend/tests/` | Funções (`test_*`) |
|---|---|---:|
| **Autenticação, JWT & RBAC** | `test_auth_login.py` (6), `test_auth_logout.py` (7), `test_auth_me.py` (6), `test_auth_refresh.py` (6), `test_auth_current_user.py` (14), `test_auth_rbac.py` (8), `test_security.py` (9) | **56** |
| **Gestão Acadêmica SENAI (`BE-020`)** | `test_courses.py` (11), `test_classes.py` (9), `test_class_students.py` (4), `test_subjects.py` (11), `test_learning_modules.py` (8), `test_competencies.py` (7), `test_enrollments.py` (10), `test_teacher_assignments.py` (5), `integration/test_academic.py` (5) | **70** |
| **Diário, Notas & Oficina (`BE-030`)** | `test_lessons.py` (9), `test_assessments.py` (7), `test_practical_tasks.py` (8), `test_class_period_guard.py` (2), `integration/test_attendance.py` (2), `unit/test_grading.py` (8) | **36** |
| **Dashboard 360°, Risco & Diagnóstico (`BE-040`)** | `test_teacher_dashboard_360.py` (3), `test_student_portal_dashboard.py` (3), `test_risk_engine.py` (7), `test_alert_resolution.py` (2), `test_self_assessment_forms.py` (6), `test_self_assessment_submit.py` (4), `test_diagnostic_service.py` (2), `test_diagnostic_discrepancies.py` (3), `integration/test_lote4_dashboard_performance_and_security.py` (4), `unit/test_lote4_risk_and_diagnostic_services.py` (7) | **41** |
| **Comunicação, Gamificação & Governança** | `test_announcements.py` (6), `test_help_requests.py` (7), `test_pedagogical_notes.py` (5), `test_gamification_badges.py` (3), `unit/test_gamification_service.py` (12), `test_audit_logs.py` (22), `unit/test_audit_service.py` (18), `test_reports.py` (8), `unit/test_report_service.py` (3) | **84** |
| **Contratos, Schemas & OpenAPI (`BE-050`)** | `test_schemas_validation.py` (12), `test_exception_handlers.py` (11), `test_openapi_docs.py` (6) | **29** |
| **Total Back-end** | **44 arquivos** | **316** |

### 2.2. Banco de Dados (`DB-001` a `DB-050`)
- **50 validadores sequenciais** (`scripts/validate-db-001.js` a `validate-db-050.js`) executados via `npm run db:validate`.
- **7 testes finais de integridade referencial** (`prisma/verify-schema-integrity.ts`, documentados em `docs/banco/50-dicionario-dados-validacao-final.md`):
  1. Bloqueio de `student_grades` órfãs (`SQLSTATE 23503`);
  2. Bloqueio de `attendance_records` órfãs;
  3. Bloqueio de `student_self_assessments` órfãs e isolamento RLS;
  4. Bloqueio de `pedagogical_notes` órfãs + exigência de trilha `audit_logs` + RLS;
  5. Proteção de período letivo fechado (`DB-029`) por trigger SQL;
  6. Remoção de PII pela política LGPD (`DB-049`) com auditoria obrigatória;
  7. Rejeição de 100% das inserções órfãs no simulador referencial.

### 2.3. Front-end — Suíte E2E dos 5 Fluxos Críticos (`FE-050`)
Especificados em [`frontend/e2e/critical-flows.spec.js`](../../frontend/e2e/critical-flows.spec.js) e verificados por [`frontend/scripts/verify-e2e-flows.js`](../../frontend/scripts/verify-e2e-flows.js):
- **`E2E-01`**: Login institucional (`/login`) e redirecionamento por RBAC (`Professor → /dashboard`, `Aluno → /aluno/painel`) com isolamento de rotas.
- **`E2E-02`**: Chamada rápida em 1 clique (`button-mark-all-present`) e avaliação de atividade prática de oficina em `/oficina`.
- **`E2E-03`**: Dashboard do Professor (`/dashboard`), gráfico de evolução por módulo (`FE-033`) com tooltip (`tooltip-module-evolution`) e navegação para `/alertas`.
- **`E2E-04`**: Portal de Autonomia do Aluno (`/aluno/painel`), Autoavaliação (`/aluno/autoavaliacao`), comparativo visual e conquistas.
- **`E2E-05`**: Canal Confidencial: estudante envia solicitação em `/aluno/ajuda` e docente responde na fila em `/comunicacao`.

---

## 3. Matriz de Casos de Teste Críticos (Positivos, Negativos e Segurança RBAC/IDOR)

| ID | Cenário / Fluxo | Tipo | Entrada / Condição | Resultado Esperado | Arquivo de Prova |
|---|---|---|---|---|---|
| **`CT-01`** | Login válido + Refresh Rotation | Positivo | Credenciais válidas em `POST /auth/login` → `POST /auth/refresh` | `200 OK`, JWT 15m, cookie `HttpOnly`, rotação de hash em `auth_sessions` | `test_auth_login.py`, `test_auth_refresh.py` |
| **`CT-02`** | Reuso de Refresh Token revogado | Negativo / Segurança | Envio de `refresh_token` já rotacionado ou pós-logout | `401 Unauthorized` e bloqueio de sessão | `test_auth_logout.py`, `test_auth_refresh.py` |
| **`CT-03`** | Acesso de `STUDENT` a rotas de gestão/auditoria | Segurança / RBAC | Token `STUDENT` em `GET /admin/audit-logs` ou `GET /dashboard/teacher/at-risk` | `403 Forbidden` | `test_auth_rbac.py`, `test_audit_logs.py` |
| **`CT-04`** | Prevenção de IDOR entre estudantes | Segurança / IDOR | Aluno A tenta consultar `/students/{aluno_B}/360`, `/pending-tasks` ou chamado de Aluno B | `403 Forbidden` (e isolamento RLS no banco) | `test_help_requests.py`, `test_lote4_dashboard_performance_and_security.py` |
| **`CT-05`** | Bloqueio de `STUDENT` em notas pedagógicas | Segurança / LGPD | `STUDENT` solicita `GET /students/{id}/pedagogical-notes` | `403 Forbidden` + evento registrado em `audit_logs` | `test_pedagogical_notes.py` |
| **`CT-06`** | Criptografia em repouso de notas pedagógicas | Segurança / LGPD | `POST /pedagogical-notes` com texto claro | Armazenado com prefixo `ENC::FERNET+AES256GCM::` e decifrado apenas para perfis autorizados pelo `visibility_scope` | `test_pedagogical_notes.py` |
| **`CT-07`** | Matrícula acima de `max_students` | Negativo | `POST /enrollments` em turma lotada ou matrícula duplicada | Rejeição com `409 Conflict` / erro de negócio sem corromper contagem | `test_enrollments.py`, `test_academic.py` |
| **`CT-08`** | Mutação em turma fechada (`COMPLETED`/`ARCHIVED`) | Negativo | Lançamento de nota, frequência ou avaliação após encerramento | Bloqueio pelo `class_period_guard` (`409`/`422`) e trigger `DB-029` | `test_class_period_guard.py` |
| **`CT-09`** | Motor de Risco Explicável (`< 75%` / atrasos) | Positivo / Ética | Aluno com frequência `74%` ou `>= 3` tarefas `LATE` | Alerta `CRITICAL`/`HIGH` com `explainable_reason`, `metric_snapshot` e `ethical_disclaimer` | `test_risk_engine.py`, `test_lote4_risk_and_diagnostic_services.py` |
| **`CT-10`** | Diagnóstico Explicável (`OVERCONFIDENCE_RISK`) | Positivo | `perceived_level - verified_level >= 1.50` em competência `SAFETY` | Classifica `OVERCONFIDENCE_RISK`, nota de limitações e dispara alerta `CRITICAL` | `test_diagnostic_service.py` |
| **`CT-11`** | Latência das rotas de Dashboard Lote 4 | Performance | Consultas em `/dashboard/teacher/classes/{id}` e `/student/me` | Resposta abaixo de `200 ms` | `test_lote4_dashboard_performance_and_security.py` |
| **`CT-12`** | Paridade do contrato OpenAPI | Contrato | Comparação entre `create_app().openapi()` e `docs/api/openapi.json` | Igualdade exata e 100% das 69 operações com `summary` e `description` | `test_openapi_docs.py` |

---

## 4. Roteiro Reproduzível de Execução dos Testes

### 4.1. Testes de Back-end (Pytest)
```bash
cd backend
# Com ambiente virtual ativo e dependências de requirements.txt instaladas:
pytest -v
# Com relatório de cobertura:
pytest --cov=app --cov-report=term-missing
```

### 4.2. Validações de Banco de Dados (Node 20+ / Docker)
```bash
# Na raiz do repositório:
npm run db:verify     # Integridade referencial, dicionário e RLS (DB-050)
npm run db:validate   # Bateria sequencial dos 50 cards (DB-001 a DB-050)
```

### 4.3. Validação do Front-end (Oxlint, Build e Fluxos E2E)
```bash
cd frontend
npm run lint          # Análise estática Oxlint
npm run build         # Verificação de empacotamento Vite sem erros
npm run test:e2e      # Verificador automatizado dos 5 fluxos críticos E2E (FE-050)
```

> [!NOTE]
> **Registro de Ambiente da Documentação (`DOC-016`)**: Durante a consolidação desta documentação em estação Windows sem Node.js/Docker/Pytest instalados no runtime local, os dados acima refletem a inspeção estática direta das **44 suítes (`316` funções `test_*`)** em `backend/tests/`, dos **50 scripts `validate-db-*.js`**, de `docs/banco/50-dicionario-dados-validacao-final.md` (`7/7` testes de integridade) e de `frontend/e2e/critical-flows.spec.js` (`5` fluxos E2E). Execute os comandos da Seção 4 em ambiente com Python/Node/Docker para geração de evidências em tempo de execução local ou pipeline CI.

---

## 5. Checklist de Validação de Aceite e Evidências

- [x] Todos os fluxos de autenticação JWT, Refresh Cookie e RBAC possuem suítes dedicadas (`56` testes).
- [x] Regras de negócio acadêmicas, chamada em lote, rubricas e bloqueio de período fechado cobertos (`106` testes).
- [x] Motor Explicável de Risco, Autoavaliação, Diagnóstico, Comunicação Confidencial, Criptografia AES-256-GCM e Auditoria cobertos (`125` testes).
- [x] Validação nativa de schema OpenAPI e igualdade com `docs/api/openapi.json` implementada (`29` testes).
- [x] Verificador E2E dos 5 fluxos críticos (`E2E-01` a `E2E-05`) e 16 rotas do Front-end estruturado em `frontend/scripts/verify-e2e-flows.js`.
- [x] Integridade referencial SQL (33 tabelas, 18 enums, 3 views, RLS em 4 tabelas) auditada em `prisma/verify-schema-integrity.ts`.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-016 | Epic: EPIC-10 | Sprint S4 | Issue #167*
