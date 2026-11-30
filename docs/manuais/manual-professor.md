# 👨‍🏫 Manual de Usabilidade do Professor e Diário Eletrônico — Sistema NEXA

> **ID do Card**: `DOC-014` | **Epic**: `EPIC-05: Dashboard Híbrido do Professor & Visão 360°`  
> **Sprint / Lote**: `Lote 4 (S4)` | **Prioridade**: `P1` | **Estimativa**: `5 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-013` — Especificação API](../api/especificacao-api-openapi.md) | ➡️ Próximo: [`DOC-015` — Manual do Aluno](./manual-aluno.md)  
> **Desbloqueia**: `DOC-019`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Acesso e Visão Geral do Ambiente Docente](#1-acesso-e-visão-geral-do-ambiente-docente)
2. [Dashboard do Professor e Indicadores-Chave (`/dashboard`)](#2-dashboard-do-professor-e-indicadores-chave-dashboard)
3. [Diário Eletrônico e Chamada Rápida em 1 Clique (`/oficina`)](#3-diário-eletrônico-e-chamada-rápida-em-1-clique-oficina)
4. [Atividades Práticas de Oficina e Rubricas Industriais (`/oficina`)](#4-atividades-práticas-de-oficina-e-rubricas-industriais-oficina)
5. [Lançamento de Notas, Análises de Desempenho e Frequência (`/desempenho` e `/frequencia`)](#5-lançamento-de-notas-análises-de-desempenho-e-frequência-desempenho-e-frequencia)
6. [Central de Alertas Explicáveis e Diretriz Ética (`/alertas`)](#6-central-de-alertas-explicáveis-e-diretriz-ética-alertas)
7. [Ficha 360° do Aluno e Observações Pedagógicas Restritas (`/alunos/:id`)](#7-ficha-360-do-aluno-e-observações-pedagógicas-restritas-alunosid)
8. [Mural da Turma e Atendimento a Pedidos de Ajuda Confidenciais (`/comunicacao`)](#8-mural-da-turma-e-atendimento-a-pedidos-de-ajuda-confidenciais-comunicacao)
9. [Gestão de Turmas, Disciplinas, Relatórios e Configurações](#9-gestão-de-turmas-disciplinas-relatórios-e-configurações)

---

## 1. Acesso e Visão Geral do Ambiente Docente

O NEXA foi projetado para uso rápido tanto em **computadores de sala dos professores** quanto em **tablets e celulares na bancada da oficina**.

### Como entrar
1. Acesse a tela inicial (`/`) e informe seu e-mail institucional e senha.
2. Caso esteja utilizando o ambiente de demonstração, selecione o perfil **Professor** (`button-role-teacher`) e clique em entrar.
3. Você será direcionado automaticamente para `/dashboard`.

### Navegação Lateral (Sidebar Docente)
- **Visão geral**: `Dashboard` (`/dashboard`)
- **Acompanhamento**: `Alunos` (`/alunos`), `Turmas` (`/turmas`), `Disciplinas` (`/disciplinas`), `Diário & Oficina` (`/oficina`), `Desempenho` (`/desempenho`), `Frequência` (`/frequencia`)
- **Gestão & Suporte**: `Alertas` (`/alertas` com contador de pendentes), `Mural & Ajuda` (`/comunicacao` com contador de chamados pendentes), `Relatórios` (`/relatorios`) e `Configurações` (`/configuracoes`).

---

## 2. Dashboard do Professor e Indicadores-Chave (`/dashboard`)

No `/dashboard` você acompanha em segundos a saúde pedagógica da turma:
1. **Cards de KPIs**: média geral da turma, percentual médio de presença, total de entregas práticas pendentes e quantidade de alunos em atenção.
2. **Gráfico de Evolução de Habilidades por Módulo (`FE-033`)**: filtre a turma desejada e passe o cursor/toque sobre cada módulo prático para visualizar **média, mediana e taxa de conclusão**.
3. **Acesso rápido aos Alertas**: clique em **Ver alertas** para ir diretamente aos casos que requerem acolhimento prioritário.

---

## 3. Diário Eletrônico e Chamada Rápida em 1 Clique (`/oficina`)

Para registrar a aula e a presença sem planilhas paralelas:

1. No menu lateral, clique em **Diário & Oficina** (`/oficina`).
2. Selecione a **Turma** e a **Disciplina/Módulo** da aula do dia.
3. Caso ainda não tenha lançado a aula no diário de bordo, informe data, carga horária (`1h` a `8h`), ambiente de oficina e resumo do conteúdo.
4. Na grade de chamada:
   - Clique em **"Marcar todos presentes"** (`1 clique`) para preencher toda a turma com `Presente (P)`.
   - Altere apenas as exceções para **`Falta (F)`**, **`Atrasado (A)`** ou **`Justificado (J)`** (informando justificativa, se aplicável).
5. Salve o registro:
   - O NEXA recalcula automaticamente o percentual acumulado de frequência de cada estudante.
   - Alunos entre **`75,0%` e `77,9%`** recebem destaque preventivo amarelo/laranja; abaixo de **`75,0%`** recebem sinalização crítica vermelha conforme limite regimental SENAI.

---

## 4. Atividades Práticas de Oficina e Rubricas Industriais (`/oficina`)

1. Na mesma página `/oficina`, alterne para a aba de **Atividades Práticas de Oficina**.
2. Para criar uma nova atividade (`POST /api/v1/practical-tasks`), informe título (ex.: *Eixo Escalonado Ø25mm H7*), módulo prático, prazo de entrega, desenho técnico de referência e os critérios da rubrica vinculados às competências (ex.: *Tolerância Dimensional ±0,02 mm*, *Acabamento Ra*, *Uso de EPIs / NR-12*).
3. Para avaliar na bancada:
   - Selecione a peça/entrega do estudante e atribua o nível (`1` a `5`) em cada critério da rubrica ou utilize o registro rápido de conclusão prática.
   - Ao salvar, a nota ponderada da tarefa é calculada e uma **evidência prática (`skill_evidences`)** é gravada automaticamente para alimentar o radar de competências e o comparativo com a autoavaliação do estudante.

---

## 5. Lançamento de Notas, Análises de Desempenho e Frequência (`/desempenho` e `/frequencia`)

- **`/desempenho`**: consulte gráficos comparativos de evolução mensal, distribuição de notas (`AV1`, `AV2`, `Oficina Prática`) e aplique filtros por disciplina, módulo e período.
- **`/frequencia`**: acompanhe a evolução da assiduidade por turma e identifique padrões de faltas em determinados turnos ou oficinas antes do fechamento do módulo.
- **Turmas Encerradas (`COMPLETED` / `ARCHIVED`)**: após o fechamento oficial do período letivo, edições diretas de notas e presenças são bloqueadas para preservar a integridade histórica do Conselho de Classe.

---

## 6. Central de Alertas Explicáveis e Diretriz Ética (`/alertas`)

Na tela `/alertas`, cada sinalização exibe **o motivo objetivo exato** calculado pelo Motor de Risco (`RiskEngineService`), evitando qualquer rótulo subjetivo:
- **Frequência**: `< 75,00%` (`CRITICAL`) ou entre `75,00%` e `77,99%` (`HIGH` preventivo).
- **Entregas Práticas em Atraso**: `2` tarefas atrasadas (`MODERATE`) ou `3+` tarefas atrasadas (`HIGH`).
- **Média abaixo do mínimo (`< 6,00`)**: `HIGH`.

Para tratar um alerta:
1. Filtre por prioridade (`Alta`, `Média`, `Baixa`).
2. Clique para marcar como **Em Acompanhamento (`ACKNOWLEDGED`)** ou **Resolvido (`RESOLVED`)** após conversar com o aluno ou aplicar recuperação paralela, registrando a ação pedagógica tomada.

> [!IMPORTANT]
> **Diretriz Ética de Interpretação Pedagógica**:
> Os alertas de risco e os diagnósticos de discrepância entre autoavaliação e avaliação prática **não constituem reprovação automática nem julgamento definitivo sobre o estudante**. Eles funcionam exclusivamente como **apoio preventivo à decisão do educador**, indicando *onde* e *por que* investigar dificuldades técnicas, insegurança na oficina ou questões de permanência escolar.

---

## 7. Ficha 360° do Aluno e Observações Pedagógicas Restritas (`/alunos/:id`)

1. Acesse **Alunos** (`/alunos`), utilize a busca ou filtre por situação (`Regular`, `Atenção`, `Crítico`) e clique no nome de um estudante para abrir `/alunos/:id`.
2. Na **Ficha 360°**, visualize em tela única:
   - Notas formativas e médias por módulo;
   - Extrato de frequência e margem restante até o limite de 25% de faltas;
   - Entregas práticas de oficina e comparativo **Autoavaliação × Avaliação Docente**;
   - Linha do tempo de marcos acadêmicos e alertas ativos.
3. **Observações Pedagógicas Criptografadas**:
   - Registre pareceres de acompanhamento escolhendo o nível de sigilo (`PRIVATE_AUTHOR` — apenas você; `TEACHERS_AND_COORD` — professores da turma e coordenação; `COORDINATION_ONLY` — exclusivo coordenação).
   - O conteúdo é criptografado com **AES-256-GCM + Fernet** no servidor e permanece estritamente bloqueado para estudantes.

---

## 8. Mural da Turma e Atendimento a Pedidos de Ajuda Confidenciais (`/comunicacao`)

1. **Mural de Avisos**: publique comunicados por turma/disciplina com nível de prioridade (`Normal`, `Importante`, `Urgente`) e opção de fixar no topo.
2. **Pedidos de Ajuda Confidenciais**:
   - Visualize a fila de dúvidas enviadas reservadamente pelos estudantes (incluindo dúvidas de operação segura de máquinas ou dificuldades em bancada).
   - Responda diretamente na thread do chamado e, ao concluir a orientação, encerre o atendimento registrando o resumo da resolução.
   - **Sigilo garantido**: outros alunos da turma nunca visualizam os chamados de colegas.

---

## 9. Gestão de Turmas, Disciplinas, Relatórios e Configurações

- **`/turmas` e `/disciplinas`**: consulte turmas ativas, lotação de vagas, módulos práticos e alocações docentes.
- **`/relatorios`**: gere e exporte relatórios consolidados da turma em **CSV** ou **JSON** (`GET /api/v1/reports/performance`) para apoiar Conselhos de Classe.
- **`/configuracoes`**: ajuste parâmetros regimentais (ex.: limite de 75% de frequência e nota mínima `6,0`), gerencie contas de acesso e consulte políticas de privacidade LGPD.

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-014 | Epic: EPIC-05 | Sprint S4 | Issue #165*
