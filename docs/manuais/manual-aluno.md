# 🎓 Manual de Usabilidade do Aluno (Portal de Autonomia e Autoavaliação) — Sistema NEXA

> **ID do Card**: `DOC-015` | **Epic**: `EPIC-06: Portal de Autonomia do Aluno & Pendências`  
> **Sprint / Lote**: `Lote 4 (S4)` | **Prioridade**: `P1` | **Estimativa**: `3 SP`  
> **Rastreabilidade**: ⬅️ Anterior: [`DOC-014` — Manual do Professor](./manual-professor.md) | ➡️ Próximo: [`DOC-016` — Plano e Relatório de Testes](../qualidade/plano-e-relatorio-testes.md)  
> **Desbloqueia**: `DOC-019`  
> **Última Revisão**: Novembro/2026

---

## 📌 Sumário

1. [Bem-vindo ao Portal de Autonomia do Aluno](#1-bem-vindo-ao-portal-de-autonomia-do-aluno)
2. [Meu Desempenho e Painel de Pendências (`/aluno/painel`)](#2-meu-desempenho-e-painel-de-pendências-alunopainel)
3. [Notas, Boletim Individual e Limite de 75% de Presença (`/aluno/notas`)](#3-notas-boletim-individual-e-limite-de-75-de-presença-alunonotas)
4. [Autoavaliação de Competências e Comparativo com o Professor (`/aluno/autoavaliacao`)](#4-autoavaliação-de-competências-e-comparativo-com-o-professor-alunoautoavaliacao)
5. [Conquistas, Níveis de Habilidade e Regras Transparentes de XP](#5-conquistas-níveis-de-habilidade-e-regras-transparentes-de-xp)
6. [Mural Oficial e Canal Confidencial para Pedir Ajuda (`/aluno/ajuda`)](#6-mural-oficial-e-canal-confidencial-para-pedir-ajuda-alunoajuda)
7. [Garantias de Privacidade e LGPD para o Estudante](#7-garantias-de-privacidade-e-lgpd-para-o-estudante)

---

## 1. Bem-vindo ao Portal de Autonomia do Aluno

O **Portal do Aluno do NEXA** foi criado para dar a você clareza total sobre sua evolução técnica nas aulas teóricas e nas oficinas práticas do SENAI — sem depender de esperar o fim do módulo para saber o que precisa melhorar.

### Como acessar
1. Entre na página inicial (`/`) com seu e-mail institucional e senha (ou selecione o perfil **Aluno** no ambiente demonstrativo).
2. Você será levado automaticamente para **`/aluno/painel`**.
3. No menu lateral (**Portal do Aluno**), você encontra 4 áreas principais:
   - **Meu Desempenho** (`/aluno/painel`)
   - **Notas & Boletim** (`/aluno/notas`)
   - **Autoavaliação & Conquistas** (`/aluno/autoavaliacao`)
   - **Mural & Pedir Ajuda** (`/aluno/ajuda`)

---

## 2. Meu Desempenho e Painel de Pendências (`/aluno/painel`)

Na tela inicial do estudante você visualiza:
- **Resumo Individual**: sua média geral atual, percentual acumulado de presença e quantidade de tarefas pendentes ou em atraso.
- **Painel de Atividades Práticas**: lista clara separando o que está **Pendente**, **Em Atraso** ou **Concluído/Avaliado**, mostrando prazos de entrega e feedbacks técnicos deixados pelo professor nas peças de bancada.
- **Gráfico Radar de Competências**: visão visual do seu nível atual (`1` a `5`) nas competências técnicas do módulo (como *Metrologia*, *Tornearia*, *Desenho Técnico* e *Segurança NR-12*).
- **Linha do Tempo de Marcos**: histórico pessoal das suas conquistas e avanços ao longo do semestre.

---

## 3. Notas, Boletim Individual e Limite de 75% de Presença (`/aluno/notas`)

Em **`/aluno/notas`**, você acompanha seus resultados oficiais:

1. **Notas por Etapa**: visualize suas notas de avaliações teóricas/formativas (`AV1`, `AV2`, `Microavaliações`) e de `Oficina Prática`, além de eventuais notas de recuperação.
2. **Termômetro Regimental de Frequência (`75%`)**:
   - No SENAI, é obrigatório atingir pelo menos **75% de presença** na carga horária para aprovação.
   - O NEXA mostra seu percentual atual e sinaliza preventivamente quando você entra na zona de atenção (**entre `75%` e `77,9%`**) ou abaixo do mínimo (**`< 75%`**), para que você consiga conversar com o professor e justificar faltas ou repor aulas a tempo.
3. **Exportar Boletim**: utilize o botão de exportação/impressão na tela para gerar seu boletim individual atualizado em PDF.

---

## 4. Autoavaliação de Competências e Comparativo com o Professor (`/aluno/autoavaliacao`)

A autoavaliação é uma ferramenta de autoconhecimento formativo — **ela não tira ponto e não reprova você**.

### Como preencher com sinceridade
1. Acesse **`/aluno/autoavaliacao`**.
2. Quando houver um formulário aberto para o seu módulo prático, avalie cada competência na escala de **`1` a `5`**:
   - **`1`** — Ainda não domino; preciso de acompanhamento próximo na bancada.
   - **`2`** — Conheço o básico, mas ainda erro procedimentos ou medições.
   - **`3`** — Executo com segurança seguindo orientações e roteiro.
   - **`4`** — Domino com boa autonomia e precisão técnica.
   - **`5`** — Domino plenamente, inclusive aplicando normas de segurança sem auxílio.
3. Informe também seu nível de confiança (`1` a `5`) e, se desejar, descreva dúvidas específicas no campo de dificuldades.

### Entendendo o Comparativo Visual (Autoavaliação × Professor)
Após você enviar sua autoavaliação e o professor avaliar suas entregas práticas, o NEXA compara os dois olhares de forma transparente:
- **Alinhado (`ALIGNED`)**: sua percepção está próxima ao observado pelo professor na oficina (`diferença <= 0,80`).
- **Atenção por Excesso de Confiança (`OVERCONFIDENCE_RISK`)**: você se avaliou bem acima do verificado nas peças práticas (`diferença >= 1,50`) — sinal para revisar tolerâncias ou normas de segurança com o instrutor.
- **Apoio por Subestimação (`UNDERCONFIDENCE_SUPPORT`)**: você executa bem na prática, mas se avaliou bem abaixo (`diferença <= -1,50`) — mostra que você já domina mais do que imagina e merece reforço de confiança.
- **Evidência Insuficiente (`INSUFFICIENT_EVIDENCE`)**: ainda não há atividades práticas avaliadas pelo professor para comparar naquela competência.

---

## 5. Conquistas, Níveis de Habilidade e Regras Transparentes de XP

Na seção de **Conquistas** em **`/aluno/autoavaliacao`**, o NEXA utiliza uma **gamificação pedagógica transparente e não-competitiva**:
- **Sem ranking público**: você **nunca** é exposto em listas comparando sua posição com a de outros colegas.
- **Critérios claros de XP e Nível**:
  - Seu nível de habilidade sobe conforme você conclui tarefas práticas avaliadas (`skill_evidences`), mantém assiduidade regular e completa módulos.
  - Cada insígnia (*badge*) exibe exatamente **o que é necessário** para desbloqueá-la (ex.: assiduidade exemplar, segurança em laboratório NR-10/NR-12, entrega prática no prazo, recuperação alcançada).

---

## 6. Mural Oficial e Canal Confidencial para Pedir Ajuda (`/aluno/ajuda`)

Em **`/aluno/ajuda`**, você conta com dois canais:

1. **Mural de Avisos da Turma**: leia comunicados fixados pelos professores, avisos de provas, cronogramas de oficina e lembretes de segurança (`Normal`, `Importante`, `Urgente`).
2. **Solicitar Ajuda Confidencial ao Professor**:
   - Teve dúvida sobre como ajustar uma máquina, interpretar um desenho técnico, ler um micrômetro ou enfrenta alguma dificuldade pessoal/pedagógica?
   - Preencha o formulário escolhendo:
     - **Categoria** (`Dúvida Técnica`, `Dificuldade Prática` ou `Apoio Pedagógico/Pessoal`);
     - **Disciplina / Módulo** e **Título/Descrição** da sua dúvida.
   - Envie o chamado e acompanhe a resposta do professor diretamente na conversa privada do chamado.

---

## 7. Garantias de Privacidade e LGPD para o Estudante

- **Isolamento estrito dos seus dados**: outros estudantes **não conseguem** ver suas notas, suas faltas, suas respostas de autoavaliação nem seus pedidos de ajuda confidenciais.
- **Confidencialidade protegida**: apenas você e os docentes/coordenação responsáveis pela sua turma visualizam seus chamados de ajuda.
- **Proteção técnica**: suas credenciais usam criptografia Bcrypt, sua sessão utiliza cookies protegidos (`HttpOnly`) e você pode solicitar anonimização dos seus dados pessoais após o encerramento do vínculo institucional conforme a LGPD (Lei nº 13.709/2018).

---

*Documento elaborado pela Squad de Documentação — Projeto Integrador SENAI.*  
*Referência: DOC-015 | Epic: EPIC-06 | Sprint S4 | Issue #166*
