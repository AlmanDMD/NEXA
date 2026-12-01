# Especificação de Requisitos — NEXA

> Documento DOC-002 · Baseado na visão do produto DOC-001 e nos módulos descritos no repositório.  
> Prioridades: **Must** (essencial), **Should** (importante), **Could** (desejável), **Won't** (fora do escopo desta versão).

## 1. Requisitos funcionais

| Código | Requisito | Prioridade | Épico / módulo |
|---|---|---|---|
| RF-01 | Permitir cadastro de usuário com identificação e credenciais válidas. | Must | EPIC-01 — Autenticação |
| RF-02 | Permitir autenticação e emissão de token de acesso. | Must | EPIC-01 |
| RF-03 | Permitir renovação e encerramento de sessão com revogação do refresh token. | Must | EPIC-01 |
| RF-04 | Aplicar permissões por papel ADMIN, COORDINATOR, TEACHER e STUDENT. | Must | EPIC-01 — RBAC |
| RF-05 | Permitir consulta do perfil do usuário autenticado. | Must | EPIC-01 |
| RF-06 | Cadastrar e consultar cursos técnicos. | Must | Gestão acadêmica |
| RF-07 | Cadastrar turmas vinculadas a cursos e períodos letivos. | Must | Gestão acadêmica |
| RF-08 | Cadastrar disciplinas vinculadas aos cursos. | Must | Gestão acadêmica |
| RF-09 | Organizar módulos de aprendizagem e competências. | Should | Currículo |
| RF-10 | Matricular estudantes em turmas e consultar situação da matrícula. | Must | Gestão acadêmica |
| RF-11 | Associar docentes a turmas e disciplinas. | Must | Gestão acadêmica |
| RF-12 | Registrar aulas ministradas no diário eletrônico. | Must | EPIC-03 — Diário |
| RF-13 | Registrar frequência de estudantes em chamada individual ou em lote. | Must | EPIC-03 |
| RF-14 | Registrar justificativas de ausência quando aplicável. | Should | EPIC-03 |
| RF-15 | Consultar histórico e percentual de frequência do estudante. | Must | EPIC-03 |
| RF-16 | Cadastrar atividades práticas e seus critérios/rubricas. | Must | EPIC-04 — Atividades |
| RF-17 | Registrar entregas e evidências de atividades práticas. | Should | EPIC-04 |
| RF-18 | Avaliar atividades práticas por critérios de competência. | Must | EPIC-04 |
| RF-19 | Cadastrar avaliações e registrar notas. | Must | Diário / avaliações |
| RF-20 | Calcular médias conforme pesos e regras configuradas. | Must | Diário / avaliações |
| RF-21 | Disponibilizar visão consolidada de desempenho para perfis autorizados. | Must | EPIC-05 — Dashboard |
| RF-22 | Exibir indicadores de frequência, notas, tarefas e evolução por módulo. | Must | EPIC-05 |
| RF-23 | Identificar sinais de risco acadêmico por regras explicáveis. | Should | EPIC-05 |
| RF-24 | Permitir acompanhamento e resolução de alertas acadêmicos. | Should | EPIC-05 |
| RF-25 | Permitir ao estudante consultar seu próprio progresso acadêmico. | Must | EPIC-06 — Portal |
| RF-26 | Permitir autoavaliação de competências práticas pelo estudante. | Should | EPIC-07 — Diagnóstico |
| RF-27 | Comparar autoavaliação com evidências/avaliações docentes, quando disponíveis. | Should | EPIC-07 |
| RF-28 | Permitir abertura e acompanhamento de pedido confidencial de apoio pedagógico. | Should | EPIC-08 — Comunicação |
| RF-29 | Permitir publicação e consulta de avisos de turma por usuários autorizados. | Should | Comunicação |
| RF-30 | Registrar ações sensíveis em trilha de auditoria e disponibilizar relatórios autorizados. | Must | EPIC-10 — Governança |

## 2. Requisitos não funcionais

As metas abaixo são **critérios propostos para validação**, não resultados de testes já comprovados.

| Código | Requisito mensurável | Prioridade | Categoria |
|---|---|---|---|
| RNF-01 | Endpoints de leitura comuns devem atingir p95 ≤ 500 ms em ambiente de homologação com carga definida. | Should | Performance |
| RNF-02 | Operações de escrita comuns devem atingir p95 ≤ 800 ms, excluídas exportações e relatórios pesados. | Should | Performance |
| RNF-03 | A API deve expor health check e permitir verificação automatizada de disponibilidade. | Must | Disponibilidade |
| RNF-04 | Senhas nunca devem ser armazenadas em texto puro; deve ser usado hash adaptativo com salt. | Must | Segurança |
| RNF-05 | Rotas privadas devem exigir autenticação e validar autorização no servidor. | Must | Segurança |
| RNF-06 | Tokens de renovação devem ser protegidos em cookie HttpOnly e ter rotação/revogação. | Must | Segurança |
| RNF-07 | Segredos devem ser fornecidos por ambiente, fora do repositório, e rotacionáveis. | Must | Segurança |
| RNF-08 | Comunicação de produção deve utilizar HTTPS/TLS; CORS deve permitir apenas origens aprovadas. | Must | Segurança |
| RNF-09 | Dados de um estudante não podem ser consultados por outro estudante sem autorização explícita. | Must | Privacidade / IDOR |
| RNF-10 | Pedidos de ajuda e observações pedagógicas devem ter escopo de acesso restrito e auditável. | Must | LGPD / Privacidade |
| RNF-11 | Dados pessoais devem ter finalidade, acesso, retenção e descarte documentados. | Must | LGPD |
| RNF-12 | Interfaces principais devem ser navegáveis por teclado e apresentar foco visível. | Should | Acessibilidade |
| RNF-13 | Formulários devem possuir rótulos, mensagens de erro compreensíveis e associação programática. | Should | Acessibilidade |
| RNF-14 | Layouts essenciais devem permanecer utilizáveis em larguras de 360 px ou superiores. | Should | Usabilidade |
| RNF-15 | A interface deve manter linguagem consistente e evitar depender exclusivamente de cor para comunicar estados. | Should | Usabilidade |

## 3. Rastreabilidade por épico

- **EPIC-01 — Autenticação, perfis e segurança:** RF-01 a RF-05; RNF-04 a RNF-10.
- **EPIC-02 — Gestão acadêmica:** RF-06 a RF-11.
- **EPIC-03 — Diário, notas e frequência:** RF-12 a RF-15 e RF-19 a RF-20.
- **EPIC-04 — Atividades práticas:** RF-16 a RF-18.
- **EPIC-05 — Dashboard e acompanhamento 360°:** RF-21 a RF-24.
- **EPIC-06/07 — Portal e diagnóstico:** RF-25 a RF-27.
- **EPIC-08 — Comunicação e apoio:** RF-28 a RF-29.
- **EPIC-10 — Governança e qualidade:** RF-30; RNF-01 a RNF-15.

## 4. Validação

Cada requisito deve ser validado por teste automatizado, inspeção da interface ou revisão técnica, conforme sua natureza. As metas de desempenho e acessibilidade precisam ser medidas em ambiente controlado antes de serem declaradas atendidas. A matriz de testes e seus resultados ficam em [Plano estratégico de testes](../qualidade/plano-e-relatorio-testes.md).

## 5. Referências

- [Documento de visão do produto (DOC-001)](./visao-produto.md)
- [Histórias de usuário (DOC-004)](./historias-usuario.md)
- [API OpenAPI](../api/openapi.json)
