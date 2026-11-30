# 🎤 Roteiro de Apresentação, Demonstração e Pitch da Banca Final SENAI — Sistema NEXA

> **ID do Card**: `DOC-019` | **Epic**: `EPIC-10: Relatórios, Governança de Dados & Qualidade`  
> **Sprint / Lote**: `Lote 5 (S5)` | **Prioridade**: `P0` | **Estimativa**: `5 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-018` — ADRs e Deploy](../arquitetura/adrs-e-deploy.md) | ➡️ Próximo: [`DOC-020` — Relatório Final](../academico/relatorio-final-nexa.md)  
> **Desbloqueia**: `DOC-020`  
> **Materiais Vinculados**: [`NEXA_Apresentacao.pptx`](../../NEXA_Apresentacao.pptx) · [`Roteiro_Apresentacao_NEXA.md`](../../Roteiro_Apresentacao_NEXA.md)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Informações da Banca e Os 4 Pilares do NEXA](#1-informações-da-banca-e-os-4-pilares-do-nexa)
2. [Estrutura Slide a Slide (`NEXA_Apresentacao.pptx` — 12 Slides)](#2-estrutura-slide-a-slide-nexa_apresentacaopptx--12-slides)
3. [Script Cronometrado de Demonstração ao Vivo (`Live Demo` — 10 Minutos)](#3-script-cronometrado-de-demonstração-ao-vivo-live-demo--10-minutos)
4. [FAQ Técnico e Pedagógico da Banca Avaliadora](#4-faq-técnico-e-pedagógico-da-banca-avaliadora)
5. [Checklist Pré-Apresentação (Zero Falhas)](#5-checklist-pré-apresentação-zero-falhas)

---

## 1. Informações da Banca e Os 4 Pilares do NEXA

- **Curso**: Tecnologia em Análise e Desenvolvimento de Sistemas (TADS) — **SENAI Gaspar Ricardo Junior (2026)**
- **Integrantes**: Ahslam Mendes, Letícia Vieira, Matheus Boff e Nicolas Pureza
- **Escopo Entregue**: **170 cards integrados** (`50 Banco de Dados` + `50 Back-end` + `50 Front-end` + `20 Documentação`)

### Os 4 Pilares Validados na Pesquisa com Usuários
1. **Dashboard Híbrido do Professor & Visão 360°**: KPIs da turma, evolução modular e alertas precoces explicáveis sem planilhas paralelas.
2. **Portal de Autonomia do Aluno**: visibilidade de pendências práticas, notas parciais e termômetro regimental de **75% de frequência**.
3. **Autoavaliação Reflexiva & Diagnóstico Explicável**: cruzamento determinístico entre percepção do estudante (`1..5`) e evidências práticas de oficina (`skill_evidences`), sem caixas-pretas.
4. **Canal Confidencial de Apoio & Sigilo LGPD**: pedidos de ajuda sem exposição pública e observações pedagógicas protegidas por criptografia `AES-256-GCM + Fernet` e RLS.

---

## 2. Estrutura Slide a Slide (`NEXA_Apresentacao.pptx` — 12 Slides)

As falas completas de apoio constam em [`Roteiro_Apresentacao_NEXA.md`](../../Roteiro_Apresentacao_NEXA.md) e nas *Speaker Notes* de `NEXA_Apresentacao.pptx`:

| Slide | Tema | Apresentador(a) | Mensagem Central |
|:---:|---|---|---|
| **1** | **Capa** | Ahslam Mendes | Apresentação do grupo, do tema NEXA e da divisão da defesa |
| **2** | **Qual é o problema?** | Ahslam Mendes | Diagnóstico tardio, falta de visibilidade prática, barreira de dúvidas e sobrecarga docente |
| **3** | **O que é o NEXA?** | Ahslam Mendes | Plataforma de inteligência pedagógica para ensino modular por competências SENAI |
| **4** | **Para que o projeto serve?** | Letícia Vieira | 5 objetivos práticos: acompanhamento contínuo, detecção precoce, cruzamento, agilidade e base para conselhos |
| **5** | **Front-end: Interface do Sistema** | Letícia Vieira | React 19 + Tailwind v4, navegação objetiva e responsividade para uso em oficina |
| **6** | **Funcionalidades e UX** | Letícia Vieira | Gráficos de evolução modular, termômetro 75% e alertas explicáveis sem rótulos |
| **7** | **Back-end: Como funciona por trás?** | Matheus Boff | API REST em Python 3.12+ / FastAPI, Pydantic v2, JWT e segurança |
| **8** | **Arquitetura em Camadas** | Matheus Boff | Separação `routers → schemas → services → repositories → models` |
| **9** | **Regras de Negócio e Processamento** | Matheus Boff | Validação, cálculo formativo, Motor de Risco (`RiskEngineService`), `DiagnosticService` e AES-256 |
| **10** | **Banco de Dados (PostgreSQL 16)** | Nicolas Pureza | Docker, modelagem 3FN (33 tabelas), 3 Views 360°, RLS e LGPD |
| **11** | **Integração Ponta a Ponta** | Nicolas Pureza | Fluxo completo em 7 passos conectando Navegador ↔ FastAPI ↔ PostgreSQL |
| **12** | **Benefícios e Encerramento** | Nicolas Pureza | Impacto institucional no SENAI, resumo dos entregáveis e abertura para perguntas |

---

## 3. Script Cronometrado de Demonstração ao Vivo (`Live Demo` — 10 Minutos)

| Tempo | Bloco / Perfil | Rota / Recurso na Tela | Ação ao Vivo & Fala-Chave |
|---|---|---|---|
| **`00:00 – 01:30`** | **Login & RBAC** | `/` (`/login`) | Mostrar tela de login institucional. Entrar como **Professor** (`button-role-teacher`) demonstrando redirecionamento direto para `/dashboard`. |
| **`01:30 – 03:30`** | **Diário & Oficina (Professor)** | `/oficina` | Selecionar turma técnica, acionar **"Marcar todos presentes" (1 clique)** e alternar 1 aluno para `Falta/Atraso`, destacando o alerta imediato do limite de **75%**. Abrir aba de **Oficina Prática** e validar peça de bancada por rubrica (tolerância + NR-12). |
| **`03:30 – 05:30`** | **Dashboard 360° & Alertas** | `/dashboard`, `/alertas`, `/alunos/:id` | Exibir KPIs e o **Gráfico de Evolução por Módulo (`FE-033`)** com tooltip de média/mediana. Abrir `/alertas` mostrando a justificativa explicável (sem caixa-preta) e entrar na **Ficha 360°** (`/alunos/:id`) registrando uma observação pedagógica restrita (criptografada `AES-256-GCM`). |
| **`05:30 – 07:30`** | **Portal do Aluno & Autoavaliação** | `/aluno/painel`, `/aluno/notas`, `/aluno/autoavaliacao` | Alternar para visão **Aluno** (`header-switch-student`). Mostrar pendências, boletim com termômetro de 75%, preencher a **Autoavaliação (1 a 5)** e exibir o comparativo visual **Autoavaliação × Docente** + **Conquistas (Badges)** sem ranking expositivo. |
| **`07:30 – 09:00`** | **Canal Confidencial (Aluno ↔ Prof)** | `/aluno/ajuda` → `/comunicacao` | No perfil Aluno, enviar dúvida técnica confidencial de bancada. Alternar para Professor em `/comunicacao`, localizar o chamado na fila e responder de forma reservada. |
| **`09:00 – 10:00`** | **API Swagger & Governança** | `/relatorios` + `http://127.0.0.1:8000/docs` | Mostrar exportação de relatório CSV/JSON para Conselho de Classe e abrir rapidamente o **Swagger UI (`/docs`)** evidenciando os 69 endpoints documentados e protegidos. |

---

## 4. FAQ Técnico e Pedagógico da Banca Avaliadora

1. **Por que vocês não usaram Machine Learning / IA generativa para prever evasão?**
   - *Resposta*: Conforme registrado na `ADR-005`, no contexto escolar uma decisão opaca ("caixa-preta") dificulta a defesa em Conselhos de Classe e gera risco de rotulação injusta. Nosso motor determinístico explicável (`RiskEngineService` e `DiagnosticService`) baseia-se em regras pedagógicas auditáveis (frequência `< 75%`/`< 78%`, atraso em oficinas, nota e discrepância de autoavaliação), sempre exibindo o motivo exato, as evidências utilizadas e uma nota ética de apoio à decisão humana.

2. **Como o sistema protege dados sensíveis de alunos e pareceres pedagógicos sob a LGPD?**
   - *Resposta*: Aplicamos *Privacy by Design* em múltiplas camadas: (a) separação `users` × `user_profiles` para anonimização irreversível (`fn_anonymize_user_lgpd`, `DB-049`) sem perder estatísticas históricas; (b) criptografia dupla camada `AES-256-GCM + Fernet` em `pedagogical_notes` (`BE-045`); (c) Row-Level Security (RLS) no PostgreSQL em 4 tabelas sensíveis; (d) bloqueio `403` + auditoria automática em `audit_logs` para qualquer acesso não autorizado; e (e) senhas com Bcrypt (`rounds=12`) e Refresh Tokens em cookies `HttpOnly`.

3. **Como garantiram que notas ou faltas não fiquem duplicadas entre módulos e disciplinas?**
   - *Resposta*: Aplicamos normalização estrita até a **3ª Forma Normal (3FN)**: cada presença existe uma única vez em `attendance_records` (ligada à aula `class_lessons`), e cada nota existe uma única vez em `student_grades` ou `submission_evaluations`. Os consolidados por módulo e turma são calculados dinamicamente pelas views SQL `vw_student_360_performance` e `vw_module_attendance_risk`.

4. **O que impede um professor de alterar notas depois de a turma ter sido encerrada no Conselho?**
   - *Resposta*: Implementamos proteção dupla (`BE-029` + `DB-029`): tanto a guarda de aplicação (`class_period_guard.py`) quanto triggers nativos no PostgreSQL bloqueiam mutações em notas, presenças e submissões quando `classes.status` está em `COMPLETED` ou `ARCHIVED`.

5. **Por que o repositório tem `prisma/schema.prisma`, SQL nativo em `BancoNexa/` e FastAPI em Python?**
   - *Resposta*: O banco PostgreSQL 16 é o contrato central compartilhado. Os scripts SQL em `BancoNexa/` e o `prisma/schema.prisma` garantem migrations versionadas com hash SHA-256 e geração automática do dicionário de dados (`DB-050`), enquanto a API em Python/FastAPI consome o mesmo schema via SQLAlchemy 2.0 (`_normalize_database_url`) para prover alto desempenho nos motores analíticos e Swagger nativo.

---

## 5. Checklist Pré-Apresentação (Zero Falhas)

- [ ] Container `nexa-postgres` ativo e saudável (`docker compose ps`).
- [ ] Migrations e seed executados sem erros (`npm run db:migrate`, `npm run db:verify`).
- [ ] Back-end rodando em `http://127.0.0.1:8000` com `/health` e `/docs` acessíveis.
- [ ] Front-end rodando em `http://localhost:5173` com zoom de navegador em `100%` e resolução `1920×1080` (ou `1366×768`).
- [ ] Backup offline em vídeo/prints da aplicação pronto caso haja queda de rede na sala da banca.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-019 | Epic: EPIC-10 | Sprint S5 | Issue #170*
