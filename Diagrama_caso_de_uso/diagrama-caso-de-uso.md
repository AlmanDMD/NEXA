# 🎭 Diagrama de Casos de Uso Formal — Sistema NEXA (SENAI)

> **ID do Card**: `DOC-005` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 1 (S1)` | **Prioridade**: `P0` | **Estimativa**: `2 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-004` — Histórias de Usuário](../docs/academico/historias-usuario.md) | ➡️ Próximo: [`DOC-006` — Diagrama de Atividades](../docs/diagramas/atividades.md)  
> **Desbloqueia**: `DOC-006`, `DOC-020`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Atores do Sistema e Hierarquia de Herança](#1-atores-do-sistema-e-hierarquia-de-herança)
2. [Diagrama Macro de Casos de Uso (Visão Executiva)](#2-diagrama-macro-de-casos-de-uso-visão-executiva)
3. [Diagrama Formal de Casos de Uso Completo (Fronteiras & Relacionamentos)](#3-diagrama-formal-de-casos-de-uso-completo-fronteiras--relacionamentos)
4. [Especificação dos Casos de Uso (`UC-01` a `UC-20`)](#4-especificação-dos-casos-de-uso-uc-01-a-uc-20)
5. [Matriz de Rastreabilidade Ator × Caso de Uso](#5-matriz-de-rastreabilidade-ator--caso-de-uso)

---

## 1. Atores do Sistema e Hierarquia de Herança

O modelo RBAC implementado no Back-end (`UserRole` em `backend/app/schemas/enums.py`) define uma **generalização comum (`Usuário Autenticado`)** especializada em **4 atores operacionais**:

```mermaid
flowchart TB
    Base["👤 Usuário Autenticado<br/>(E-mail institucional + JWT + HttpOnly Refresh)"]
    Aluno["🎓 Aluno (STUDENT)<br/>Estudante Técnico SENAI"]
    Prof["👔 Professor (TEACHER)<br/>Instrutor de Oficina e Teoria"]
    Coord["🏛️ Coordenador (COORDINATOR)<br/>Supervisão Pedagógica"]
    Admin["🛡️ Administrador (ADMIN)<br/>TI & Governança LGPD"]

    Aluno -->|"herda autenticação"| Base
    Prof -->|"herda autenticação"| Base
    Coord -->|"herda permissões docentes + gestão"| Prof
    Admin -->|"herda administração + auditoria"| Coord
```

| Ator | Papel RBAC | Fronteira de Responsabilidade |
|---|---|---|
| **Aluno** | `STUDENT` | Consulta apenas os próprios dados: desempenho, boletim, frequência (meta 75%), pendências práticas, autoavaliação, conquistas/badges, mural da turma e pedidos de ajuda confidenciais. |
| **Professor** | `TEACHER` | Atua nas turmas/disciplinas alocadas (`teacher_assignments`): registra aulas, realiza chamada rápida em 1 clique, cria/avalia atividades práticas por rubricas, lança notas formativas, monitora Dashboard 360° e alertas explicáveis, registra notas pedagógicas restritas e responde chamados de ajuda. |
| **Coordenador** | `COORDINATOR` | Gerencia cursos, turmas, disciplinas, matrizes de competência, matrículas e alocações docentes; supervisiona alertas e pareceres restritos (`TEACHERS_AND_COORD` / `COORDINATION_ONLY`) e exporta relatórios para Conselhos de Classe. |
| **Administrador** | `ADMIN` | Responsável por governança técnica, gestão global de contas, auditoria imutável (`audit_logs`), backup/restauração (`DB-048`) e execução de retenção/anonimização LGPD (`DB-049`). |

---

## 2. Diagrama Macro de Casos de Uso (Visão Executiva)

Evolução formal do diagrama preliminar original ([`image.png`](./image.png)), substituindo verbos genéricos por ações concretas do domínio acadêmico SENAI:

```mermaid
flowchart LR
    Aluno["🎓 Aluno SENAI<br/>(STUDENT)"]
    Prof["👔 Professor<br/>(TEACHER)"]
    Coord["🏛️ Coordenação<br/>(COORDINATOR)"]
    Admin["🛡️ Admin TI<br/>(ADMIN)"]

    subgraph NEXA["Sistema NEXA — Fronteira da Plataforma"]
        direction TB
        M1(["Autenticar Sessão e Renovar JWT"])
        M2(["Gerenciar Estrutura Curricular e Matrículas"])
        M3(["Registrar Aulas, Chamada e Avaliar Rubricas de Oficina"])
        M4(["Monitorar Dashboard 360° e Alertas Explicáveis"])
        M5(["Consultar Portal do Aluno, Autoavaliação e Conquistas"])
        M6(["Comunicar Avisos, Pedidos de Ajuda e Notas Criptografadas"])
        M7(["Exportar Relatórios, Auditar Ações e Anonimizar LGPD"])
    end

    Aluno --> M1
    Aluno --> M5
    Aluno --> M6

    Prof --> M1
    Prof --> M3
    Prof --> M4
    Prof --> M6
    Prof --> M7

    Coord --> M1
    Coord --> M2
    Coord --> M4
    Coord --> M6
    Coord --> M7

    Admin --> M1
    Admin --> M2
    Admin --> M7
```

---

## 3. Diagrama Formal de Casos de Uso Completo (Fronteiras & Relacionamentos)

Mapeamento completo cobrindo autenticação, gestão curricular, diário eletrônico, oficina prática, diagnóstico explicável, comunicação segura, gamificação e governança LGPD:

```mermaid
flowchart LR
    Aluno["🎓 Aluno<br/>(STUDENT)"]
    Prof["👔 Professor<br/>(TEACHER)"]
    Coord["🏛️ Coordenação<br/>(COORDINATOR)"]
    Admin["🛡️ Admin<br/>(ADMIN)"]

    subgraph Fronteira["Fronteira do Sistema NEXA (SPA React + API FastAPI)"]
        direction TB

        subgraph Auth["EPIC-01: Autenticação & RBAC"]
            UC01(["UC-01: Autenticar com JWT e HttpOnly Cookie"])
            UC02(["UC-02: Renovar ou Encerrar Sessão"])
            UC03(["UC-03: Gerenciar Usuários e Perfis RBAC"])
        end

        subgraph Academico["EPIC-02: Estrutura Curricular SENAI"]
            UC04(["UC-04: Gerenciar Cursos, Turmas e Disciplinas"])
            UC05(["UC-05: Estruturar Módulos Práticos e Competências"])
            UC06(["UC-06: Matricular Estudantes e Alocar Docentes"])
        end

        subgraph DiarioOficina["EPIC-03 & EPIC-04: Diário & Oficina Prática"]
            UC07(["UC-07: Registrar Aula Ministrada em Oficina"])
            UC08(["UC-08: Realizar Chamada Rápida em 1 Clique (P/F/A/J)"])
            UC09(["UC-09: Cadastrar Tarefas e Rubricas Industriais"])
            UC10(["UC-10: Avaliar Entrega Prática e Gerar Evidências"])
            UC11(["UC-11: Lançar Notas Formativas e Consolidar Médias"])
        end

        subgraph Inteligencia["EPIC-05 & EPIC-07: Dashboards & Diagnóstico"]
            UC12(["UC-12: Monitorar Dashboard 360° e Ficha do Aluno"])
            UC13(["UC-13: Executar Motor Explicável de Risco e Alertas"])
            UC14(["UC-14: Gerir Formulários e Cruzar Autoavaliação x Evidência"])
        end

        subgraph Portal["EPIC-06 & EPIC-09: Portal do Aluno & Gamificação"]
            UC15(["UC-15: Consultar Desempenho, Pendências e Boletim"])
            UC16(["UC-16: Submeter Autoavaliação Reflexiva (1 a 5)"])
            UC17(["UC-17: Acompanhar Insígnias e Nível de Habilidade"])
        end

        subgraph ComunicacaoGov["EPIC-08 & EPIC-10: Comunicação & Governança"]
            UC18(["UC-18: Solicitar Ajuda Confidencial e Responder Chamados"])
            UC19(["UC-19: Publicar Avisos no Mural e Registrar Nota AES-256"])
            UC20(["UC-20: Exportar Relatórios, Auditar Logs e Anonimizar LGPD"])
        end
    end

    Aluno --> UC01
    Aluno --> UC02
    Aluno --> UC15
    Aluno --> UC16
    Aluno --> UC17
    Aluno --> UC18

    Prof --> UC01
    Prof --> UC02
    Prof --> UC07
    Prof --> UC08
    Prof --> UC09
    Prof --> UC10
    Prof --> UC11
    Prof --> UC12
    Prof --> UC13
    Prof --> UC14
    Prof --> UC18
    Prof --> UC19
    Prof --> UC20

    Coord --> UC01
    Coord --> UC04
    Coord --> UC05
    Coord --> UC06
    Coord --> UC12
    Coord --> UC13
    Coord --> UC19
    Coord --> UC20

    Admin --> UC01
    Admin --> UC03
    Admin --> UC04
    Admin --> UC06
    Admin --> UC20

    UC08 -.->|"<<include>> recálculo de frequência"| UC13
    UC10 -.->|"<<include>> registra skill_evidences"| UC14
    UC10 -.->|"<<extend>> desbloqueia badge"| UC17
    UC16 -.->|"<<include>> dispara cruzamento"| UC14
```

---

## 4. Especificação dos Casos de Uso (`UC-01` a `UC-20`)

| Código | Caso de Uso | Atores | Regra de Negócio / Endpoint & Rota |
|---|---|---|---|
| **`UC-01`** | Autenticar com JWT e HttpOnly Cookie | Todos | Valida e-mail e hash Bcrypt; emite `access_token` (15m) + `refresh_token` (`HttpOnly`). Rota FE: `/` e `/login`; API: `POST /api/v1/auth/login`. |
| **`UC-02`** | Renovar ou Encerrar Sessão | Todos | Rotaciona `refresh_token` com detecção de reuso (`/auth/refresh`) ou revoga sessão (`/auth/logout`). |
| **`UC-03`** | Gerenciar Usuários e Perfis RBAC | Admin, Coordenação | Cadastra usuários com `UserRole` (`POST /api/v1/auth/register`) e configura parâmetros em `/configuracoes`. |
| **`UC-04`** | Gerenciar Cursos, Turmas e Disciplinas | Admin, Coordenação | CRUD de `courses`, `classes` (com transição de status) e `subjects`. Rotas FE: `/turmas`, `/disciplinas`. |
| **`UC-05`** | Estruturar Módulos Práticos e Competências | Admin, Coordenação, Professor | Define módulos sequenciais (`learning_modules`), competências (`TECHNICAL`, `SAFETY`, `PROCEDURAL`) e pesos (`module_competencies`). |
| **`UC-06`** | Matricular Estudantes e Alocar Docentes | Admin, Coordenação | Valida capacidade `max_students` da turma (`/api/v1/enrollments`) e vincula docentes (`/api/v1/teacher-assignments`). Rota FE: `/alunos`. |
| **`UC-07`** | Registrar Aula Ministrada em Oficina | Professor, Coordenação | Registra encontro letivo (`1..8h`), módulo e ambiente de laboratório (`POST /api/v1/lessons`). Rota FE: `/oficina`. |
| **`UC-08`** | Realizar Chamada Rápida em 1 Clique | Professor, Coordenação | Lança `PRESENT`, `ABSENT`, `LATE` ou `JUSTIFIED` em lote (`POST /lessons/{id}/attendance`), atualiza `attendance_rate` e alerta abaixo de `78%`/`75%`. |
| **`UC-09`** | Cadastrar Tarefas e Rubricas Industriais | Professor, Coordenação | Cria atividade prática com critérios de tolerância/NR-10/NR-12 (`POST /api/v1/practical-tasks`) e gera entregas `PENDING`. |
| **`UC-10`** | Avaliar Entrega Prática e Gerar Evidências | Professor, Coordenação | Pontua rubricas na escala `1..5` (`POST /tasks/{id}/evaluations`), gera `skill_evidences` e atualiza conquistas. |
| **`UC-11`** | Lançar Notas Formativas e Consolidar Médias | Professor, Coordenação | Cria avaliações (`/assessments`), lança notas em lote (`/assessments/{id}/grades`) e consolida médias (`/classes/{id}/calculate-averages`) respeitando bloqueio de turma fechada. |
| **`UC-12`** | Monitorar Dashboard 360° e Ficha do Aluno | Professor, Coordenação, Admin | Exibe KPIs da turma (`/dashboard/teacher/classes/{id}`), evolução por módulo (`/desempenho`, `/frequencia`) e ficha individual (`/alunos/:id`). |
| **`UC-13`** | Executar Motor Explicável de Risco e Alertas | Professor, Coordenação, Admin | Avalia frequência (`<75%` / `<78%`), tarefas atrasadas (`>=2` / `>=3`) e médias, gerando alertas com justificativa e resolução auditada (`/alerts/{id}/resolve`, `/alertas`). |
| **`UC-14`** | Gerir Formulários e Cruzar Autoavaliação × Evidência | Professor, Coordenação | Cria formulários (`/self-assessments/forms`) e executa diagnóstico explicável (`ALIGNED`, `OVERCONFIDENCE_RISK`, `UNDERCONFIDENCE_SUPPORT`, `INSUFFICIENT_EVIDENCE`). |
| **`UC-15`** | Consultar Desempenho, Pendências e Boletim | Aluno | Acessa `/aluno/painel` (`/dashboard/student/me`), `/aluno/notas` (`/students/{id}/attendance`), pendências (`/students/{id}/pending-tasks`) e exportação de boletim. |
| **`UC-16`** | Submeter Autoavaliação Reflexiva (1 a 5) | Aluno | Registra nível percebido e confiança por competência dentro da janela do módulo (`POST /self-assessments/submit`). Rota FE: `/aluno/autoavaliacao`. |
| **`UC-17`** | Acompanhar Insígnias e Nível de Habilidade | Aluno | Consulta XP, níveis e badges desbloqueadas sem rankings competitivos (`GET /gamification/badges`). |
| **`UC-18`** | Solicitar Ajuda Confidencial e Responder Chamados | Aluno, Professor, Coordenação | Aluno abre chamado privado (`/aluno/ajuda`); docente/coordenação atende e responde na thread (`/comunicacao`, `/api/v1/help-requests`). |
| **`UC-19`** | Publicar Avisos no Mural e Registrar Nota AES-256 | Professor, Coordenação | Publica avisos em `/announcements` e registra observações restritas criptografadas em `/pedagogical-notes` (bloqueado para `STUDENT`). |
| **`UC-20`** | Exportar Relatórios, Auditar Logs e Anonimizar LGPD | Professor, Coordenação, Admin | Exporta relatórios CSV/JSON (`/reports/performance`), consulta `audit_logs` (`/admin/audit-logs`, Admin/Coord) e executa backup/anonimização LGPD (`DB-048`/`DB-049`, Admin). |

---

## 5. Matriz de Rastreabilidade Ator × Caso de Uso

| Caso de Uso | `STUDENT` (Aluno) | `TEACHER` (Professor) | `COORDINATOR` (Coordenação) | `ADMIN` (TI / Governança) |
|---|:---:|:---:|:---:|:---:|
| `UC-01` — Autenticar com JWT e HttpOnly Cookie | ✅ | ✅ | ✅ | ✅ |
| `UC-02` — Renovar ou Encerrar Sessão | ✅ | ✅ | ✅ | ✅ |
| `UC-03` — Gerenciar Usuários e Perfis RBAC | ❌ | ❌ | ✅ *(Consulta/apoio)* | ✅ |
| `UC-04` — Gerenciar Cursos, Turmas e Disciplinas | ❌ | 🔍 *(Leitura)* | ✅ | ✅ |
| `UC-05` — Estruturar Módulos Práticos e Competências | ❌ | ✅ | ✅ | ✅ |
| `UC-06` — Matricular Estudantes e Alocar Docentes | ❌ | 🔍 *(Lista turma)* | ✅ | ✅ |
| `UC-07` — Registrar Aula Ministrada em Oficina | ❌ | ✅ | ✅ | ✅ |
| `UC-08` — Realizar Chamada Rápida em 1 Clique | ❌ | ✅ | ✅ | ✅ |
| `UC-09` — Cadastrar Tarefas e Rubricas Industriais | ❌ | ✅ | ✅ | ✅ |
| `UC-10` — Avaliar Entrega Prática e Gerar Evidências | ❌ | ✅ | ✅ | ✅ |
| `UC-11` — Lançar Notas Formativas e Consolidar Médias | ❌ | ✅ | ✅ | ✅ |
| `UC-12` — Monitorar Dashboard 360° e Ficha do Aluno | ❌ | ✅ | ✅ | ✅ |
| `UC-13` — Executar Motor Explicável de Risco e Alertas | ❌ | ✅ | ✅ | ✅ |
| `UC-14` — Gerir Formulários e Cruzar Autoavaliação × Evidência | 🔍 *(Próprio)* | ✅ | ✅ | ✅ |
| `UC-15` — Consultar Desempenho, Pendências e Boletim | ✅ | 🔍 *(Via 360°)* | 🔍 *(Via 360°)* | ❌ |
| `UC-16` — Submeter Autoavaliação Reflexiva (1 a 5) | ✅ | ❌ | ❌ | ❌ |
| `UC-17` — Acompanhar Insígnias e Nível de Habilidade | ✅ | ❌ | ❌ | ❌ |
| `UC-18` — Solicitar Ajuda Confidencial e Responder Chamados | ✅ *(Abrir/ler próprio)* | ✅ *(Responder turma)* | ✅ *(Responder)* | ✅ *(Suporte)* |
| `UC-19` — Publicar Avisos no Mural e Registrar Nota AES-256 | 🔍 *(Só mural)* | ✅ | ✅ | ✅ |
| `UC-20` — Exportar Relatórios, Auditar Logs e Anonimizar LGPD | ❌ | ✅ *(Relatórios)* | ✅ *(Relatórios + Logs)* | ✅ *(Total)* |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-005 | Epic: EPIC-01 | Sprint S1 | Issue #66*
