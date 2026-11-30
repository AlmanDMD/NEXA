# 📖 Catálogo Mestre de Histórias de Usuário e Critérios de Aceitação — Sistema NEXA

> **ID do Card**: `DOC-004` | **Epic**: `EPIC-01: Autenticação, Perfis (RBAC) & Segurança`  
> **Sprint / Lote**: `Lote 1 (S1)` | **Prioridade**: `P0` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-003` — Personas e Jornadas](../design/personas-jornadas.md) | ➡️ Próximo: [`DOC-005` — Diagrama de Casos de Uso](../../Diagrama_caso_de_uso/diagrama-caso-de-uso.md)  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Objetivo e Estrutura Gherkin](#1-objetivo-e-estrutura-gherkin)
2. [Histórias de Autenticação, Segurança e Gestão Acadêmica (`US-01` a `US-06`)](#2-histórias-de-autenticação-segurança-e-gestão-acadêmica-us-01-a-us-06)
3. [Histórias de Diário de Classe e Oficina Prática (`US-07` a `US-12`)](#3-histórias-de-diário-de-classe-e-oficina-prática-us-07-a-us-12)
4. [Histórias de Dashboard 360°, Risco Explicável e Portal do Aluno (`US-13` a `US-18`)](#4-histórias-de-dashboard-360-risco-explicável-e-portal-do-aluno-us-13-a-us-18)
5. [Histórias de Autoavaliação, Comunicação, Gamificação e Governança (`US-19` a `US-24`)](#5-histórias-de-autoavaliação-comunicação-gamificação-e-governança-us-19-a-us-24)

---

## 1. Objetivo e Estrutura Gherkin

Este catálogo consolida **24 Histórias de Usuário (`US-01` a `US-24`)** cobrindo todos os **10 Épicos** do MVP do Sistema NEXA. Cada história segue o padrão ágil **Como [ator], quero [ação], para [benefício]**, acompanhada de cenário **Gherkin (`Dado / Quando / Então`)**, critérios verificáveis e vínculo direto com as issues e cards de engenharia do repositório `AlmanDMD/NEXA`.

---

## 2. Histórias de Autenticação, Segurança e Gestão Acadêmica (`US-01` a `US-06`)

### `US-01` — Login Seguro com JWT e Refresh Token em Cookie HttpOnly
- **Vínculos GitHub / Backlog**: `BE-005` (`#26`), `BE-006` (`#27`), `BE-008` (`#29`), `FE-009` (`#50`), `DB-008` (`#9`)
- **História**: *Como usuário do sistema NEXA (Professor, Coordenador, Aluno ou Admin), quero autenticar-me com e-mail institucional e senha, para acessar com segurança apenas os recursos autorizados ao meu perfil.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que possuo uma conta ativa cadastrada com senha Bcrypt válida
  Quando envio POST /api/v1/auth/login com e-mail e senha corretos
  Então recebo HTTP 200 com access_token JWT (validade de 15 minutos)
  E um cookie HttpOnly "refresh_token" (validade de 7 dias) é gravado na sessão em auth_sessions
  E o Front-end redireciona "STUDENT" para /aluno/painel e "TEACHER"/"COORDINATOR"/"ADMIN" para /dashboard.
  ```

### `US-02` — Renovação Rotativa e Encerramento de Sessão
- **Vínculos GitHub / Backlog**: `BE-006` (`#27`), `BE-007` (`#28`), `BE-010` (`#31`), `FE-010` (`#51`)
- **História**: *Como usuário autenticado, quero que minha sessão seja renovada automaticamente ao expirar o token de acesso e revogada ao sair, para trabalhar continuamente na oficina sem perder segurança.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que possuo um refresh_token válido e não revogado em cookie HttpOnly
  Quando envio POST /api/v1/auth/refresh
  Então o token anterior é marcado como revogado em auth_sessions e um novo par de tokens é emitido
  E caso um token já revogado seja reutilizado, a sessão é bloqueada com HTTP 401.
  ```

### `US-03` — Proteção de Rotas por Papel (RBAC) e Isolamento de Dados
- **Vínculos GitHub / Backlog**: `BE-009` (`#30`), `FE-008` (`#49`)
- **História**: *Como Administrador de Segurança, quero garantir que estudantes não acessem rotas docentes/administrativas e professores acessem apenas suas turmas alocadas, para cumprir a LGPD e o princípio do menor privilégio.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que estou autenticado com o perfil STUDENT
  Quando tento acessar GET /api/v1/dashboard/teacher/at-risk ou GET /api/v1/admin/audit-logs
  Então a API responde HTTP 403 Forbidden
  E nenhuma informação de outros alunos é retornada no payload.
  ```

### `US-04` — Gestão de Cursos Técnicos e Turmas Acadêmicas SENAI
- **Vínculos GitHub / Backlog**: `BE-011` (`#32`), `BE-012` (`#33`), `FE-011` (`#52`), `FE-012` (`#53`), `DB-011` (`#12`), `DB-012` (`#13`)
- **História**: *Como Coordenador Pedagógico, quero cadastrar cursos técnicos, turmas com turno e período letivo e gerenciar seu ciclo de vida, para estruturar o calendário modular do SENAI.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que estou autenticado como COORDINATOR ou ADMIN
  Quando crio um curso com código único e uma turma vinculada com max_students = 30
  Então o sistema persiste ambos com HTTP 201
  E impede a desativação do curso enquanto houver turmas com status ACTIVE.
  ```

### `US-05` — Estruturação de Disciplinas, Módulos Práticos e Competências
- **Vínculos GitHub / Backlog**: `BE-013` (`#34`), `BE-014` (`#35`), `BE-015` (`#36`), `FE-013` (`#54`), `FE-014` (`#55`), `FE-015` (`#56`), `DB-013`..`DB-016` (`#14`..`#17`)
- **História**: *Como Coordenador ou Professor, quero organizar disciplinas em módulos práticos sequenciais associados a competências técnicas e de segurança, para alinhar as avaliações à MSEP/SENAI.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado uma disciplina cadastrada em um curso técnico
  Quando crio um módulo prático e vinculo competências com weight e required_level entre 1 e 5
  Então GET /api/v1/modules/{module_id}/competencies retorna a matriz completa ordenada.
  ```

### `US-06` — Matrícula de Estudantes com Controle de Vagas e Alocação Docente
- **Vínculos GitHub / Backlog**: `BE-016`..`BE-019` (`#37`..`#40`), `FE-016`..`FE-020` (`#57`..`#61`), `DB-017`..`DB-019` (`#18`..`#20`)
- **História**: *Como Coordenador, quero matricular estudantes em turmas respeitando o limite de vagas e alocar professores às disciplinas, para garantir integridade acadêmica e permissões corretas no diário.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado uma turma ativa com max_students atingido
  Quando tento realizar uma nova matrícula via POST /api/v1/enrollments
  Então a API rejeita a operação com erro de conflito/negócio (HTTP 409/422) mantendo a atomicidade das vagas
  E alterações de status da matrícula gravam registro obrigatório em audit_logs.
  ```

---

## 3. Histórias de Diário de Classe e Oficina Prática (`US-07` a `US-12`)

### `US-07` — Registro de Aula no Diário de Classe
- **Vínculos GitHub / Backlog**: `BE-021` (`#102`), `FE-021` (`#132`), `DB-021` (`#72`)
- **História**: *Como Professor, quero registrar a aula ministrada indicando módulo, carga horária e oficina utilizada, para manter o diário de bordo atualizado e pré-inicializar a chamada.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que sou docente alocado à turma e disciplina
  Quando envio POST /api/v1/lessons com lesson_date, workload_hours entre 1 e 8 e topic_summary
  Então a aula é criada (HTTP 201) e os registros iniciais de presença são preparados para os alunos matriculados.
  ```

### `US-08` — Chamada Rápida em 1 Clique com Recálculo de Frequência
- **Vínculos GitHub / Backlog**: `BE-022` (`#103`), `BE-023` (`#104`), `FE-022` (`#133`), `FE-023` (`#134`), `DB-022` (`#73`)
- **História**: *Como Professor na oficina, quero registrar a presença de toda a turma em 1 clique e ajustar exceções (`ABSENT`, `LATE`, `JUSTIFIED`), para economizar tempo de bancada e calcular automaticamente a frequência regimental.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado uma aula registrada no diário de classe
  Quando aciono "Marcar todos presentes" e submeto POST /api/v1/lessons/{lesson_id}/attendance
  Então todos os registros de attendance_records são persistidos atomicamente
  E o campo attendance_rate de cada matrícula é recalculado na hora
  E a interface exibe destaque visual caso a frequência fique abaixo de 75%.
  ```

### `US-09` — Cadastro de Atividades Práticas com Rubricas Industriais
- **Vínculos GitHub / Backlog**: `BE-024` (`#105`), `FE-024` (`#135`), `DB-023` (`#74`), `DB-024` (`#75`)
- **História**: *Como Professor de Oficina, quero cadastrar tarefas práticas com critérios de rubrica ligados a tolerâncias dimensionais e normas de segurança (NR-10/NR-12), para avaliar o desempenho técnico com objetividade.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado um módulo prático ativo em uma turma
  Quando crio uma tarefa prática via POST /api/v1/practical-tasks com lista de task_criteria e pesos
  Então a tarefa é salva e entregas com status PENDING são geradas automaticamente para os estudantes ativos da turma.
  ```

### `US-10` — Avaliação Rápida de Peça Prática na Bancada
- **Vínculos GitHub / Backlog**: `BE-025` (`#106`), `FE-025` (`#136`), `FE-026` (`#137`), `DB-025` (`#76`), `DB-026` (`#77`), `DB-033` (`#84`)
- **História**: *Como Professor na bancada, quero avaliar os critérios de rubrica de uma entrega prática na escala de 1 a 5, para registrar imediatamente a conclusão e alimentar as evidências de competência do aluno.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado uma submissão pendente ou entregue de tarefa prática
  Quando envio POST /api/v1/tasks/{task_id}/evaluations com os níveis atingidos por critério
  Então a submissão passa para EVALUATED com final_task_score calculada
  E registros correspondentes são gravados em skill_evidences para cada competência avaliada.
  ```

### `US-11` — Lançamento de Notas Formativas e Cálculo de Médias Ponderadas
- **Vínculos GitHub / Backlog**: `BE-027` (`#108`), `BE-028` (`#109`), `FE-027` (`#138`), `FE-028` (`#139`), `DB-027` (`#78`), `DB-028` (`#79`)
- **História**: *Como Professor, quero lançar notas e recuperações de avaliações formativas em lote e consolidar as médias ponderadas da turma, para manter o boletim atualizado sem planilhas paralelas.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado avaliações cadastradas com pesos definidos e notas lançadas em lote
  Quando aciono POST /api/v1/classes/{class_id}/calculate-averages
  Então o sistema calcula as médias ponderadas e atualiza final_grade em enrollments
  E qualquer retificação de nota anterior gera registro em audit_logs.
  ```

### `US-12` — Proteção de Período Letivo Fechado
- **Vínculos GitHub / Backlog**: `BE-029` (`#110`), `DB-029` (`#80`)
- **História**: *Como Coordenador Acadêmico, quero impedir alterações em notas, frequências e avaliações de turmas já encerradas (`COMPLETED` ou `ARCHIVED`), para garantir integridade histórica dos resultados aprovados.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado uma turma com status COMPLETED ou ARCHIVED
  Quando um usuário tenta lançar nova frequência, nota ou avaliação prática na turma
  Então a API e os triggers de banco bloqueiam a operação (HTTP 409/422 / exceção SQL) preservando os dados fechados.
  ```

---

## 4. Histórias de Dashboard 360°, Risco Explicável e Portal do Aluno (`US-13` a `US-18`)

### `US-13` — Dashboard Híbrido do Professor com Evolução de Módulos
- **Vínculos GitHub / Backlog**: `BE-031` (`#112`), `FE-031` (`#142`), `FE-033` (`#144`), `DB-036` (`#87`)
- **História**: *Como Professor, quero visualizar um dashboard consolidado da turma com KPIs, evolução de habilidades por módulo e tabela filtrável de estudantes, para identificar tendências pedagógicas em segundos.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que acesso /dashboard autenticado como docente da turma
  Quando consulto GET /api/v1/dashboard/teacher/classes/{class_id}
  Então visualizo média da turma, frequência média, tarefas pendentes, alertas ativos e o gráfico de evolução modular em < 200ms.
  ```

### `US-14` — Motor Explicável de Identificação Precoce de Risco
- **Vínculos GitHub / Backlog**: `BE-032` (`#113`), `BE-033` (`#114`), `FE-032` (`#143`), `DB-034` (`#85`), `DB-037` (`#88`)
- **História**: *Como Professor e Coordenador, quero que o sistema sinalize precocemente alunos em risco com justificativa legível e ação pedagógica sugerida, para intervir semanas antes do fechamento do módulo.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado um estudante com frequência em 76% (entre 75% e 78%) ou com 3 tarefas práticas atrasadas
  Quando executo POST /api/v1/dashboard/teacher/classes/{class_id}/evaluate-risk
  Então um alerta acadêmico é criado com explainable_reason detalhando os números exatos, metric_snapshot, ação recomendada e nota ética de que o alerta não constitui reprovação automática.
  ```

### `US-15` — Ficha 360° do Estudante e Resolução de Alertas
- **Vínculos GitHub / Backlog**: `BE-031` (`#112`), `BE-039` (`#120`), `FE-034` (`#145`)
- **História**: *Como Professor, quero abrir a ficha completa de um aluno e registrar o acompanhamento/resolução de seus alertas, para conduzir mentorias baseadas em evidências.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado um alerta acadêmico ativo na Ficha 360° (/alunos/:id)
  Quando altero seu status para ACKNOWLEDGED ou RESOLVED via PATCH /api/v1/alerts/{id}/resolve
  Então o histórico de intervenção é persistido e auditado com autor, data e observação.
  ```

### `US-16` — Portal de Autonomia do Estudante
- **Vínculos GitHub / Backlog**: `BE-034` (`#115`), `FE-035` (`#146`), `FE-038` (`#149`), `FE-039` (`#150`), `DB-039` (`#90`)
- **História**: *Como Estudante SENAI, quero visualizar meu painel individual com progresso, radar de competências e linha do tempo de marcos, para ter autonomia sobre minha formação técnica.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que acesso /aluno/painel autenticado como STUDENT
  Quando o painel consulta GET /api/v1/dashboard/student/me
  Então visualizo exclusivamente meus dados de frequência, notas, competências no radar e marcos em student_milestone_history.
  ```

### `US-17` — Acompanhamento de Tarefas Pendentes e Boletim Individual
- **Vínculos GitHub / Backlog**: `BE-026` (`#107`), `BE-023` (`#104`), `FE-036` (`#147`), `FE-037` (`#148`)
- **História**: *Como Estudante, quero consultar minhas tarefas práticas pendentes/atrasadas, notas por etapa e extrato de frequência com alerta de 75%, para evitar surpresas no fim do módulo.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que possuo tarefas práticas e notas registradas em minha matrícula
  Quando acesso /aluno/notas e o painel de pendências
  Então visualizo o termômetro de frequência (meta >= 75%), tarefas ordenadas por prazo e consigo exportar meu boletim individual.
  ```

### `US-18` — Usabilidade Responsiva em Bancada e Acessibilidade WCAG AA
- **Vínculos GitHub / Backlog**: `FE-040` (`#151`), `FE-049` (`#160`)
- **História**: *Como usuário em dispositivo móvel ou com necessidades de acessibilidade, quero navegar por todo o NEXA via teclado e telas pequenas sem quebra de layout, para usar o sistema tanto na oficina quanto no desktop.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que acesso o NEXA em viewport mobile (375px) ou via navegação por Tab
  Quando abro a sidebar recolhível ou aciono o Skip Link para #conteudo-principal
  Então os menus e tabelas adaptam-se sem corte horizontal e os controles possuem foco visível e rótulos acessíveis.
  ```

---

## 5. Histórias de Autoavaliação, Comunicação, Gamificação e Governança (`US-19` a `US-24`)

### `US-19` — Formulário e Submissão de Autoavaliação de Competências
- **Vínculos GitHub / Backlog**: `BE-035` (`#116`), `BE-036` (`#117`), `FE-041` (`#152`), `DB-031` (`#82`), `DB-032` (`#83`)
- **História**: *Como Estudante, quero responder à autoavaliação de competências práticas dentro da janela definida pelo professor, para refletir sobre meu domínio técnico antes do encerramento do módulo.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado um formulário de autoavaliação ativo dentro da janela [opens_at, closes_at]
  Quando envio POST /api/v1/self-assessments/submit com perceived_level (1..5) e confidence_score (1..5)
  Então minhas respostas são gravadas com isolamento RLS e não podem ser vistas por outros estudantes.
  ```

### `US-20` — Diagnóstico Explicável: Autoavaliação vs. Evidência Docente
- **Vínculos GitHub / Backlog**: `BE-037` (`#118`), `BE-038` (`#119`), `FE-042` (`#153`), `DB-035` (`#86`), `DB-038` (`#89`)
- **História**: *Como Professor e Estudante, quero visualizar o cruzamento entre a autoavaliação e as evidências práticas de oficina, para identificar excesso de confiança ou insegurança com transparência.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado respostas de autoavaliação e registros em skill_evidences para a turma
  Quando o motor é executado via POST /api/v1/classes/{class_id}/diagnostics/evaluate
  Então cada competência é classificada em ALIGNED, OVERCONFIDENCE_RISK (gap >= 1.50), UNDERCONFIDENCE_SUPPORT (gap <= -1.50) ou INSUFFICIENT_EVIDENCE com nota explícita de limitações.
  ```

### `US-21` — Mural Oficial de Avisos da Turma
- **Vínculos GitHub / Backlog**: `BE-041` (`#122`), `BE-042` (`#123`), `FE-043` (`#154`), `DB-041` (`#92`)
- **História**: *Como Professor, quero publicar, editar e fixar avisos importantes por turma e disciplina, para centralizar comunicados oficiais de oficina e cronogramas.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que sou docente da turma
  Quando publico um aviso com prioridade URGENT e pinned = true via POST /api/v1/announcements
  Então os alunos matriculados nessa turma visualizam o aviso fixado no topo ao consultar GET /api/v1/announcements.
  ```

### `US-22` — Canal Confidencial de Ajuda e Observações Pedagógicas Criptografadas
- **Vínculos GitHub / Backlog**: `BE-043`..`BE-045` (`#124`..`#126`), `FE-044`..`FE-046` (`#155`..`#157`), `DB-042`..`DB-044` (`#93`..`#95`)
- **História**: *Como Estudante, quero enviar dúvidas técnicas confidenciais ao professor, e como Professor, quero registrar observações pedagógicas protegidas por criptografia, para garantir acolhimento seguro e sigilo LGPD.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que um estudante abre um chamado via POST /api/v1/help-requests e um docente registra nota em POST /api/v1/pedagogical-notes
  Quando outro estudante tenta consultar o chamado ou um aluno tenta listar pedagogical_notes
  Então a API bloqueia o acesso com HTTP 403 e registra tentativa indevida em audit_logs
  E o conteúdo em pedagogical_notes permanece cifrado com AES-256-GCM + Fernet no banco de dados.
  ```

### `US-23` — Gamificação Pedagógica Transparente Sem Ranking Punitivo
- **Vínculos GitHub / Backlog**: `BE-046` (`#127`), `BE-047` (`#128`), `FE-047` (`#158`), `DB-045` (`#96`), `DB-046` (`#97`)
- **História**: *Como Estudante, quero acompanhar meu nível de habilidade e conquistas desbloqueadas com regras explícitas, para me motivar com meu progresso pessoal sem comparação expositiva com colegas.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que concluí atividades práticas com bom desempenho ou mantive assiduidade exemplar
  Quando consulto GET /api/v1/gamification/badges
  Então recebo meu nível atual, badges desbloqueadas, critérios transparentes de XP e zero exposição de ranking entre alunos.
  ```

### `US-24` — Exportação de Relatórios, Auditoria LGPD e Backup Seguro
- **Vínculos GitHub / Backlog**: `BE-048` (`#129`), `BE-049` (`#130`), `FE-048` (`#159`), `DB-048` (`#99`), `DB-049` (`#100`)
- **História**: *Como Coordenador e Administrador, quero exportar relatórios consolidados de turma, consultar logs de auditoria sanitizados e executar backups e anonimização LGPD, para assegurar governança acadêmica e conformidade legal.*
- **Critérios de Aceitação (Gherkin)**:
  ```gherkin
  Dado que acesso GET /api/v1/reports/performance?format=csv ou GET /api/v1/admin/audit-logs com perfil autorizado
  Quando solicito a exportação ou auditoria
  Então o relatório CSV/JSON é gerado com os indicadores da turma e os logs ocultam senhas e tokens
  E os scripts npm run db:backup e npm run db:lgpd-anonymize mantêm integridade SHA-256 e estatística.
  ```

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-004 | Epic: EPIC-01 | Sprint S1 | Issue #65*
