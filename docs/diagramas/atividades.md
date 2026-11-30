# 🔄 Diagramas de Atividades dos Fluxos Críticos — Sistema NEXA

> **ID do Card**: `DOC-006` | **Epic**: `EPIC-03: Diário de Classe: Notas & Frequência`  
> **Sprint / Lote**: `Lote 2 (S2)` | **Prioridade**: `P1` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-005` — Casos de Uso](../../Diagrama_caso_de_uso/diagrama-caso-de-uso.md) | ➡️ Próximo: [`DOC-007` — Arquitetura C4](./arquitetura-c4.md)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Objetivo dos Diagramas de Atividades](#1-objetivo-dos-diagramas-de-atividades)
2. [Fluxo Crítico 1 — Chamada Rápida em 1 Clique (com Atraso/Justificativa e Regra 75%)](#2-fluxo-crítico-1--chamada-rápida-em-1-clique-com-atrasojustificativa-e-regra-75)
3. [Fluxo Crítico 2 — Registro e Avaliação Prática de Oficina por Rubricas e Tolerâncias](#3-fluxo-crítico-2--registro-e-avaliação-prática-de-oficina-por-rubricas-e-tolerâncias)
4. [Regras de Exceção e Guardas Transacionais](#4-regras-de-exceção-e-guardas-transacionais)

---

## 1. Objetivo dos Diagramas de Atividades

Este documento modela os dois processos operacionais de maior frequência em sala e oficina do NEXA:
1. **Chamada Rápida em 1 Clique** (`BE-021`, `BE-022`, `FE-022`, `FE-023`, `DB-021`, `DB-022`, `DB-029`);
2. **Registro e Avaliação Prática de Oficina por Rubricas** (`BE-024`, `BE-025`, `FE-024`, `FE-025`, `FE-026`, `DB-023`..`DB-026`, `DB-033`).

Ambos os diagramas utilizam **raias (swimlanes)** separando responsabilidades entre **Professor (Usuário)**, **Front-end (React SPA)**, **Back-end (FastAPI)** e **Banco de Dados (PostgreSQL 16)**.

---

## 2. Fluxo Crítico 1 — Chamada Rápida em 1 Clique (com Atraso/Justificativa e Regra 75%)

```mermaid
flowchart TB
    subgraph Raia_Usuario["👤 Usuário (Professor / Instrutor)"]
        U1([Início: Abre /oficina])
        U2[Seleciona Turma e Aula do Dia]
        U3[Aciona 'Marcar todos presentes' em 1 clique]
        U4{Algum aluno ausente,<br/>atrasado ou justificado?}
        U5[Ajusta status individual:<br/>ABSENT / LATE / JUSTIFIED<br/>+ horas ausentes e nota]
        U6[Clica em 'Salvar Chamada']
        U7([Visualiza confirmação e destaques < 75%])
    end

    subgraph Raia_Frontend["💻 Front-end (React 19 + Tailwind)"]
        F1[Carrega lista de alunos ativos e mapa P/F/A/J]
        F2[Preenche lote em memória com PRESENT]
        F3[Envia POST /api/v1/lessons/:id/attendance]
        F4{Resposta HTTP 200?}
        F5[Exibe Toast de erro / período fechado]
        F6[Atualiza indicadores visuais 75% / 78%]
    end

    subgraph Raia_Backend["⚙️ Back-end (FastAPI)"]
        B1[Valida JWT + RBAC TEACHER/COORD + alocação na turma]
        B2[Valida schema BatchAttendanceRequestSchema]
        B3{Turma está COMPLETED<br/>ou ARCHIVED?}
        B4[Retorna HTTP 409/422 Período Fechado]
        B5{Status é LATE<br/>ou JUSTIFIED?}
        B6[Calcula absent_hours proporcional<br/>e valida justification_note]
        B7[Recalcula attendance_rate na matrícula]
        B8{Frequência < 78%<br/>ou < 75%?}
        B9[Sinaliza alerta preventivo HIGH ou CRITICAL]
    end

    subgraph Raia_Banco["🗄️ Banco de Dados (PostgreSQL 16)"]
        D1[(SELECT class_lessons, enrollments, classes)]
        D2[(Trigger DB-029 verifica status da turma)]
        D3[(UPSERT attendance_records<br/>UNIQUE lesson_id, student_id)]
        D4[(UPDATE enrollments.attendance_rate)]
        D5[(INSERT/UPDATE academic_alerts & audit_logs)]
    end

    U1 --> U2 --> F1 --> D1 --> U3 --> F2 --> U4
    U4 -->|Sim| U5 --> U6
    U4 -->|Não| U6
    U6 --> F3 --> B1 --> B2 --> B3
    B3 -->|Sim| B4 --> F5
    B3 -->|Não| B5
    B5 -->|Sim| B6 --> D2
    B5 -->|Não| D2
    D2 --> D3 --> B7 --> D4 --> B8
    B8 -->|Sim| B9 --> D5 --> F4
    B8 -->|Não| F4
    F4 -->|Sim| F6 --> U7
    F4 -->|Não| F5
```

### Decisões Modeladas no Fluxo de Chamada
- **Status `PRESENT`**: `absent_hours = 0`, presença integral contabilizada na carga horária da aula (`1..8h`).
- **Status `LATE` (Atrasado)**: registra horas ausentes parciais (`absent_hours > 0` e `< workload_hours`), preservando precisão no cálculo acumulado de faltas por hora.
- **Status `JUSTIFIED` (Justificado)**: exige ou aceita `justification_note` (atestado/convocação) para rastreabilidade pedagógica em Conselhos de Classe.
- **Status `ABSENT` (Falta)**: contabiliza `absent_hours = workload_hours`; ao cair abaixo de **`78,00%`** gera alerta preventivo `HIGH` e abaixo de **`75,00%`** gera alerta `CRITICAL` (`ATTENDANCE_CRITICAL_BELOW_75`).

---

## 3. Fluxo Crítico 2 — Registro e Avaliação Prática de Oficina por Rubricas e Tolerâncias

```mermaid
flowchart TB
    subgraph Raia_Usuario2["👤 Usuário (Professor na Bancada)"]
        P1([Início: Abre aba Oficina Prática em /oficina])
        P2[Seleciona entrega pendente do aluno na bancada]
        P3[Inspeciona peça/medição:<br/>Paquímetro, Micrômetro, NR-10/NR-12]
        P4{Tolerância dimensional e<br/>segurança EPI conformes?}
        P5[Atribui nível 3 a 5 nos critérios<br/>e registra feedback técnico positivo]
        P6[Atribui nível 1 a 2 nos critérios<br/>e descreve desvio de medida/EPI]
        P7[Confirma avaliação da peça prática]
        P8([Visualiza status EVALUATED e nível atualizado])
    end

    subgraph Raia_Frontend2["💻 Front-end (React 19 + Modal de Rubrica)"]
        FE1[Renderiza critérios de task_criteria<br/>com peso e nível mínimo exigido]
        FE2[Valida preenchimento de todos os critérios]
        FE3[Envia POST /api/v1/tasks/:task_id/evaluations]
        FE4{HTTP 200 OK?}
        FE5[Exibe alerta de erro / validação]
        FE6[Atualiza card da entrega e badge de conclusão]
    end

    subgraph Raia_Backend2["⚙️ Back-end (FastAPI — PracticalTaskService)"]
        BE1[Valida JWT, RBAC e vínculo docente com a turma]
        BE2[Valida TaskEvaluationRequestSchema e range 1..5]
        BE3{Turma ativa?<br/>Período aberto?}
        BE4[Bloqueia mutação HTTP 409/422]
        BE5[Calcula média ponderada final_task_score]
        BE6{Todos critérios >= min_acceptable_level<br/>e segurança conforme?}
        BE7[Marca conclusão aprovada na competência]
        BE8[Marca necessidade de mentoria/reforço]
        BE9[Dispara geração de skill_evidences<br/>e avaliação de Gamificação BE-047]
    end

    subgraph Raia_Banco2["🗄️ Banco de Dados (PostgreSQL 16)"]
        DB1[(SELECT practical_tasks, task_criteria, task_submissions)]
        DB2[(INSERT/UPSERT submission_evaluations)]
        DB3[(UPDATE task_submissions status='EVALUATED', final_task_score)]
        DB4[(INSERT skill_evidences<br/>verified_level 1.00..5.00)]
        DB5[(INSERT student_achievements / milestone_history)]
    end

    P1 --> FE1 --> DB1 --> P2 --> P3 --> P4
    P4 -->|Sim| P5 --> P7
    P4 -->|Não| P6 --> P7
    P7 --> FE2 --> FE3 --> BE1 --> BE2 --> BE3
    BE3 -->|Não| BE4 --> FE5
    BE3 -->|Sim| BE5 --> DB2 --> DB3 --> BE6
    BE6 -->|Sim| BE7 --> BE9
    BE6 -->|Não| BE8 --> BE9
    BE9 --> DB4 --> DB5 --> FE4
    FE4 -->|Sim| FE6 --> P8
    FE4 -->|Não| FE5
```

---

## 4. Regras de Exceção e Guardas Transacionais

| Ponto de Decisão | Regra Aplicada | Comportamento no Sistema |
|---|---|---|
| **Turma Encerrada (`DB-029`)** | `classes.status IN ('COMPLETED', 'ARCHIVED')` | `class_period_guard.py` (Back-end) e triggers SQL (Banco) bloqueiam gravação de presença, notas e avaliações práticas. |
| **Critério de Segurança (`SAFETY`)** | Competências ligadas a NR-10 / NR-12 / EPI | Falha ou superestimação na autoavaliação em critério de segurança eleva prioridade no `DiagnosticService` para `CRITICAL`. |
| **Atomicidade de Lote** | Chamada e avaliação multi-critério | Operações executadas em transação única SQLAlchemy: se um item falhar na validação, nenhum registro parcial é gravado. |

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-006 | Epic: EPIC-03 | Sprint S2 | Issue #67*
