# Manual de uso — Professor e Diário Eletrônico

> **DOC-014** · Guia funcional baseado nas rotas e módulos existentes no front-end. Os nomes dos menus podem mudar conforme a versão da interface. Este documento não substitui treinamento institucional nem validação de usabilidade com docentes.

## 1. Acesso e navegação

1. Abra a aplicação web do NEXA no endereço fornecido pela equipe.
2. Entre com uma conta autorizada para o perfil docente.
3. Confirme que o menu de professor está disponível.
4. Use o menu lateral para acessar Dashboard, Alunos, Turmas, Disciplinas, Diário & Oficina, Desempenho, Frequência, Alertas, Mural & Ajuda e Relatórios.

Rotas presentes no front-end:
- `/dashboard` — visão geral.
- `/alunos` e `/alunos/:id` — lista e ficha do estudante.
- `/turmas` — turmas.
- `/disciplinas` — disciplinas.
- `/oficina` — diário e atividades práticas.
- `/desempenho` e `/frequencia` — indicadores.
- `/alertas` — alertas acadêmicos.
- `/comunicacao` — mural e pedidos de ajuda.
- `/relatorios` — relatórios.
- `/configuracoes` — configurações.

## 2. Consultar o painel docente

1. Acesse **Dashboard**.
2. Selecione a turma ou o recorte disponível.
3. Observe os indicadores de desempenho, frequência e atividades.
4. Abra a ficha de um estudante para consultar o contexto antes de decidir uma intervenção.
5. Trate indicadores como sinais para investigação pedagógica, não como diagnóstico definitivo.

## 3. Consultar alunos e turmas

1. Acesse **Alunos** para localizar estudantes.
2. Use os filtros disponíveis para restringir a busca.
3. Abra o registro do estudante para consultar sua ficha 360°.
4. Acesse **Turmas** para consultar grupos e estudantes vinculados.
5. Em **Disciplinas**, confira o contexto curricular disponível.

O professor deve consultar apenas informações relacionadas às turmas e atividades sob sua responsabilidade.

## 4. Registrar aula e frequência

1. Acesse **Diário & Oficina**.
2. Selecione a turma, disciplina e aula correspondente.
3. Confira a lista de estudantes antes de registrar a chamada.
4. Marque a situação de frequência de cada estudante conforme o registro real da aula.
5. Revise os dados e confirme o envio, quando a ação estiver disponível.
6. Acesse **Frequência** para conferir o extrato e identificar registros que precisam de correção.

Não registre presença por estimativa. Justificativas e retificações devem seguir as regras da instituição.

## 5. Avaliar atividades práticas

1. Abra **Diário & Oficina**.
2. Localize a atividade prática e o módulo correspondente.
3. Leia os critérios/rubricas antes de avaliar.
4. Compare a evidência apresentada com cada critério.
5. Registre a avaliação de forma objetiva e fundamentada.
6. Revise antes de salvar e comunique ao estudante os pontos de melhoria.

A avaliação deve refletir evidências observáveis e critérios previamente definidos, evitando julgamentos pessoais.

## 6. Interpretar alertas e desempenho

1. Acesse **Alertas** ou **Desempenho**.
2. Abra o alerta para consultar os fatores que contribuíram para sua classificação.
3. Confira frequência, notas, atividades pendentes e histórico antes de agir.
4. Registre uma ação de acompanhamento quando aplicável.
5. Reavalie o caso após a intervenção.

Um alerta não substitui a avaliação do professor. Evite rotular estudantes ou tomar decisões disciplinares exclusivamente com base em indicadores automatizados.

## 7. Usar a ficha 360°

1. Na lista de alunos, abra o estudante desejado.
2. Consulte as seções de notas, frequência, atividades, competências e alertas que estiverem disponíveis.
3. Compare informações ao longo do tempo.
4. Compartilhe apenas informações necessárias com profissionais autorizados.

## 8. Responder pedidos de ajuda confidenciais

1. Acesse **Mural & Ajuda**.
2. Consulte apenas solicitações às quais seu perfil tenha permissão.
3. Leia a mensagem em ambiente privado.
4. Responda com orientação respeitosa, objetiva e acolhedora.
5. Atualize o estado do atendimento conforme o fluxo disponível.
6. Não copie o conteúdo para grupos, planilhas abertas ou canais externos.

Pedidos confidenciais devem ser tratados com acesso mínimo necessário. Em situações de risco imediato, siga os protocolos oficiais da instituição.

## 9. Boas práticas e privacidade

- Use sua própria conta e encerre a sessão ao terminar.
- Não compartilhe senhas nem tokens.
- Acesse somente dados necessários à atividade docente.
- Evite exportar dados pessoais sem finalidade autorizada.
- Não inclua informações sensíveis em comentários livres sem necessidade.
- Comunique suspeitas de acesso indevido à equipe responsável.

## 10. Limites desta versão do manual

O repositório contém as rotas e componentes descritos acima, mas a disponibilidade operacional de cada ação depende da integração e da configuração do ambiente. Os passos devem ser validados em uma sessão real com um professor antes de serem considerados treinamento institucional aprovado.

## Referências

- [Personas e jornadas (DOC-003)](../design/personas-jornadas.md)
- [Requisitos (DOC-002)](../academico/requisitos.md)
- [API OpenAPI](../api/openapi.json)
- [Política de segurança e LGPD](../governanca/seguranca-lgpd-backup.md)
