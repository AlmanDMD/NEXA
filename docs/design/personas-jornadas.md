# 👥 Personas, Matriz de Perfis de Usuário e Jornadas de Uso — Sistema NEXA

> **ID do Card**: `DOC-003` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 1 (S1)` | **Prioridade**: `P1` | **Estimativa**: `2 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-002` — Requisitos](../academico/requisitos.md) | ➡️ Próximo: [`DOC-004` — Histórias de Usuário](../academico/historias-usuario.md)  
> **Desbloqueia**: `DOC-014` (Manual do Professor), `DOC-015` (Manual do Aluno)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Objetivo e Contexto de Uso em Oficina](#1-objetivo-e-contexto-de-uso-em-oficina)
2. [Personas Representativas (4 Perfis)](#2-personas-representativas-4-perfis)
3. [Mapa de Empatia — Oficina e Sala Técnica SENAI](#3-mapa-de-empatia--oficina-e-sala-técnica-senai)
4. [Matriz de Perfis e Permissões (RBAC)](#4-matriz-de-perfis-e-permissões-rbac)
5. [Jornadas de Uso Passo a Passo](#5-jornadas-de-uso-passo-a-passo)

---

## 1. Objetivo e Contexto de Uso em Oficina

Este documento define as **personas reais**, o **mapa de empatia**, a **matriz de perfis RBAC** e as **jornadas de uso** do Sistema **NEXA**, garantindo que a experiência de interface (`frontend/`) e os contratos de API (`backend/`) atendam ao ambiente real de ensino técnico SENAI — incluindo **uso em tablet ou celular dentro da oficina mecânica**, com mãos ocupadas entre medições e necessidade de registros rápidos.

---

## 2. Personas Representativas (4 Perfis)

### 2.1. Persona 1 — Estudante de Oficina (`STUDENT`)
- **Nome Fictício**: **Lucas Ferreira**, 19 anos
- **Curso / Contexto**: Técnico em Mecânica Industrial (2º módulo — Tornearia Mecânica e Metrologia Dimensional, turno noturno, trabalha como aprendiz durante o dia).
- **Dispositivo Principal**: Smartphone Android e computador compartilhado do laboratório SENAI.
- **Dores**:
  - Acredita estar indo bem na teoria, mas erra leituras de tolerância (`±0,02 mm`) no micrômetro e só descobre o impacto na nota no final do módulo.
  - Sente vergonha de interromper a aula ou perguntar diante dos colegas sobre regulagem de ferramenta ou uso de EPI por medo de parecer despreparado.
  - Perde o controle de quais peças práticas estão pendentes ou próximas do prazo.
- **Objetivos no NEXA**:
  - Visualizar claramente o que precisa entregar e quanto falta para atingir o mínimo de **75% de frequência**.
  - Comparar sua autoavaliação com os apontamentos reais do instrutor e pedir orientação técnica de forma discreta pelo canal confidencial.

### 2.2. Persona 2 — Professor / Instrutor de Prática (`TEACHER`)
- **Nome Fictício**: **Carlos Eduardo** (45 anos) / **Mariana Costa** (referência nas telas do protótipo)
- **Atuação**: Instrutor técnico SENAI de Usinagem, Ajustagem e Metrologia; leciona para 4 turmas simultâneas (manhã e noite), totalizando ~110 estudantes.
- **Dispositivo Principal**: Tablet de bancada / smartphone durante a aula prática na oficina e notebook na sala dos professores.
- **Dores**:
  - Perde 20 a 30 minutos no fim do turno transcrevendo anotações de prancheta (presenças, peças avaliadas, ocorrências de segurança NR-12) para planilhas isoladas.
  - Não consegue perceber rapidamente qual aluno começou a acumular pequenas faltas ou atrasos em tarefas de bancada antes do conselho de classe.
  - Precisa registrar observações pedagógicas sensíveis sobre um aluno sem que colegas ou o próprio sistema exponham o conteúdo indevidamente.
- **Objetivos no NEXA**:
  - Fazer chamada em **1 clique** (*"Marcar todos presentes"*) e validar rubricas práticas direto da bancada em menos de 2 minutos.
  - Enxergar no **Dashboard 360°** os alertas explicáveis (*por que* o aluno está em atenção) e responder dúvidas confidenciais enviadas pelos alunos.

### 2.3. Persona 3 — Coordenadora Pedagógica (`COORDINATOR`)
- **Nome Fictício**: **Helena Ramos**, 39 anos
- **Atuação**: Supervisora e Coordenadora Pedagógica da unidade SENAI; organiza Conselhos de Classe, acompanha indicadores de evasão e gerencia matrizes curriculares.
- **Dispositivo Principal**: Desktop/notebook corporativo.
- **Dores**:
  - Recebe planilhas defasadas apenas na véspera do Conselho de Classe, sem tempo hábil para acolhimento preventivo de estudantes em risco.
  - Tem dificuldade de cruzar assiduidade, desempenho em oficina e registros de acompanhamento multidisciplinar de forma rastreável e aderente à LGPD.
- **Objetivos no NEXA**:
  - Consultar visão consolidada por turma e Ficha 360° dos estudantes, acessar pareceres com escopo `COORDINATION_ONLY`/`TEACHERS_AND_COORD` e exportar relatórios em CSV/JSON para o Conselho de Classe.

### 2.4. Persona 4 — Administrador de Sistema / TI (`ADMIN`)
- **Nome Fictício**: **Rafael Mendes**, 31 anos
- **Atuação**: Analista de Infraestrutura e Segurança da unidade SENAI; mantém o servidor Docker/PostgreSQL, contas de acesso e conformidade LGPD.
- **Dispositivo Principal**: Desktop / terminal administrativo.
- **Dores**:
  - Risco de exposição de segredos, falta de trilha de auditoria em alterações sensíveis de notas e necessidade de executar rotinas de backup e anonimização LGPD sem quebrar relatórios estatísticos.
- **Objetivos no NEXA**:
  - Auditar ações sensíveis via `/api/v1/admin/audit-logs`, garantir integridade de backups (`DB-048`) e executar anonimização irreversível (`DB-049`) quando solicitado.

---

## 3. Mapa de Empatia — Oficina e Sala Técnica SENAI

| Dimensão | Estudante (`Lucas`, 19) | Professor (`Carlos/Mariana`, 45) |
|---|---|---|
| **O que vê?** | Máquinas operatrizes, paquímetros, desenhos técnicos, colegas aparentemente mais rápidos na execução das peças. | 25–30 alunos distribuídos em bancadas diferentes, pranchetas de papel, mensagens dispersas e prazos de fechamento de módulo. |
| **O que ouve?** | *"Tem que atingir 75% de presença e entregar todas as peças dentro da tolerância."* | Coordenação cobrando prevenção de evasão; alunos perguntando *"Professor, passei na peça?"* e *"Quantas faltas eu tenho?"*. |
| **O que pensa e sente?** | Insegurança para perguntar dúvidas básicas na frente da turma; ansiedade por não saber onde exatamente está errando. | Comprometimento com a formação técnica e segurança (NR-12), mas exaustão com retrabalho burocrático após o expediente. |
| **O que faz e fala?** | Anota tarefas no celular, tenta resolver sozinho na bancada ou espera o fim da aula para falar baixo com o professor. | Avalia peças visualmente e com instrumentos de medição, anota em papel durante a aula e digita tudo depois em casa. |

---

## 4. Matriz de Perfis e Permissões (RBAC)

Alinhada aos 4 papéis do enum `UserRole` (`ADMIN`, `COORDINATOR`, `TEACHER`, `STUDENT`) implementados em `backend/app/core/security.py` e aos 2 modos de visualização do protótipo Front-end (`Professor` e `Aluno`):

| Funcionalidade / Recurso | `ADMIN` | `COORDINATOR` | `TEACHER` | `STUDENT` |
|---|:---:|:---:|:---:|:---:|
| Login, Refresh Token e `/auth/me` | ✅ | ✅ | ✅ | ✅ |
| CRUD de Cursos, Turmas, Disciplinas e Matrículas | ✅ | ✅ | 🔍 Leitura (turmas/disciplinas) | ❌ |
| Alocação Docente (`teacher_assignments`) | ✅ | ✅ | ❌ | ❌ |
| Diário de Classe, Chamada em Lote e Avaliações | ✅ | ✅ | ✅ (Turmas alocadas) | 🔍 Própria frequência |
| Cadastro e Avaliação de Tarefas Práticas / Rubricas | ✅ | ✅ | ✅ (Turmas alocadas) | 🔍 Próprias pendências |
| Dashboard da Turma, Motor de Risco e Ficha 360° | ✅ | ✅ | ✅ (Turmas alocadas) | ❌ |
| Portal de Autonomia do Aluno (`/dashboard/student/me`) | ❌ | ❌ | ❌ | ✅ (Apenas próprios dados) |
| Criar/Gerenciar Formulários de Autoavaliação | ✅ | ✅ | ✅ (Turmas alocadas) | 🔍 Listar formulários da turma |
| Submeter Autoavaliação (`1..5`) | ❌ | ❌ | ❌ | ✅ |
| Executar Motor de Diagnóstico Explicável | ✅ | ✅ | ✅ (Turmas alocadas) | 🔍 Próprias discrepâncias |
| Publicar/Editar/Excluir Avisos no Mural | ✅ | ✅ | ✅ | 🔍 Leitura da turma |
| Abrir Pedido de Ajuda Confidencial (`help_requests`) | ❌ | ❌ | ❌ | ✅ |
| Responder / Encerrar Pedido de Ajuda | ✅ | ✅ | ✅ (Da turma) | ✅ (Responder no próprio chamado) |
| Registrar/Ler Observações Pedagógicas Criptografadas | ✅ | ✅ (Conforme escopo) | ✅ (Conforme escopo/turma) | ❌ (Bloqueado e auditado) |
| Gamificação e Badges (`/gamification/badges`) | ❌ | ❌ | ❌ | ✅ |
| Exportar Relatórios de Turma (CSV / JSON) | ✅ | ✅ | ✅ (Turmas alocadas) | ❌ |
| Consultar Logs de Auditoria (`/admin/audit-logs`) | ✅ | ✅ | ❌ | ❌ |

---

## 5. Jornadas de Uso Passo a Passo

### 5.1. Jornada do Professor — Aula Prática, Chamada e Avaliação na Oficina (Tablet/Celular)

```mermaid
journey
    title Jornada do Professor na Oficina SENAI
    section Preparação e Chamada
      Acessa NEXA no tablet da bancada: 5: Professor
      Abre Diário & Oficina (/oficina): 5: Professor
      Registra aula e clica "Marcar todos presentes": 5: Professor
      Ajusta 1 falta e 1 atraso manualmente: 4: Professor
    section Avaliação Prática na Bancada
      Seleciona atividade "Eixo Escalonado Ø25mm": 5: Professor
      Avalia tolerância e EPI na rubrica (1 a 5): 5: Professor
      Salva avaliação e gera skill_evidence automática: 5: Professor
    section Acompanhamento e Apoio
      Verifica alerta explicável no Dashboard (/alertas): 4: Professor
      Responde dúvida confidencial do aluno (/comunicacao): 5: Professor
```

1. **Login e Seleção da Turma**: Professor acessa `/` no tablet ou navegador, faz login e é direcionado ao `/dashboard`.
2. **Chamada Rápida em 1 Clique (`/oficina`)**: Seleciona a turma, registra a aula do dia (ex.: *Oficina de Tornearia 02 — 4h*) e aciona **"Marcar todos presentes"**, alterando apenas eventuais ausentes/atrasados/justificados. O sistema recalcula imediatamente o percentual de presença e sinaliza se algum aluno se aproximou de `< 78%` ou `< 75%`.
3. **Registro e Avaliação Prática (`/oficina`)**: Na aba de Oficina Prática, abre a tarefa da bancada, avalia os critérios da rubrica (ex.: tolerância dimensional `±0,02 mm`, acabamento Ra, uso de EPIs/NR-12) e conclui em 1 clique. O Back-end registra `submission_evaluations` e `skill_evidences` automaticamente.
4. **Triagem de Alertas e Mentoria (`/alertas` e `/alunos/:id`)**: Ao notar um alerta explicável (ex.: *3 tarefas atrasadas + frequência 76%*), abre a Ficha 360° do aluno (`/alunos/:id`), registra um acompanhamento pedagógico criptografado e marca o alerta como em acompanhamento.
5. **Resposta a Chamado Confidencial (`/comunicacao`)**: Verifica a fila de pedidos de ajuda e envia orientação técnica reservada ao estudante antes da próxima prática.

### 5.2. Jornada do Estudante — Pendências, Autoavaliação e Solicitação de Mentoria

```mermaid
journey
    title Jornada do Estudante no Portal de Autonomia
    section Consulta de Situação
      Faz login e acessa /aluno/painel: 5: Aluno
      Confere frequência (meta >= 75%) e tarefas atrasadas: 4: Aluno
      Consulta boletim detalhado em /aluno/notas: 5: Aluno
    section Autoavaliação e Reflexão
      Acessa /aluno/autoavaliacao: 5: Aluno
      Informa domínio percebido (1 a 5) nas competências: 4: Aluno
      Compara autopercepção vs avaliação docente no radar: 5: Aluno
    section Apoio Seguro
      Abre /aluno/ajuda e envia dúvida confidencial de bancada: 5: Aluno
      Recebe resposta privada do professor: 5: Aluno
```

1. **Acesso ao Portal (`/aluno/painel`)**: O estudante entra com seu e-mail institucional e visualiza imediatamente sua média geral, o termômetro do limite regimental de **75% de frequência** e o painel de tarefas práticas pendentes, concluídas e em atraso.
2. **Boletim Individual (`/aluno/notas`)**: Consulta as notas parciais (`AV1`, `AV2`, `Oficina Prática`) por disciplina e pode gerar/exportar o boletim individual.
3. **Autoavaliação e Comparativo (`/aluno/autoavaliacao`)**: Preenche o questionário de autoavaliação de competências (escala `1 a 5` + nível de confiança), visualiza o comparativo transparente com as evidências registradas pelo professor e acompanha suas insígnias/badges desbloqueadas.
4. **Pedido de Ajuda Confidencial (`/aluno/ajuda`)**: Ao sentir dificuldade em um procedimento ou norma de segurança na oficina, preenche o pedido de ajuda indicando disciplina, categoria, urgência e descrição. Somente o estudante autor e os docentes/coordenadores autorizados da turma têm acesso ao chamado.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-003 | Epic: EPIC-01 | Sprint S1 | Issue #64*
