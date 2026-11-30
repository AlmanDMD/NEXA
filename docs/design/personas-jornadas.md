# Personas, perfis e jornadas — NEXA

> DOC-003 · Personas fictícias construídas como arquétipos de projeto. Não representam entrevistas ou pessoas reais. Devem ser validadas com usuários do público-alvo antes de orientar decisões definitivas.

## 1. Personas

### Persona 1 — Estudante de curso técnico
**Nome fictício:** Lucas, 19 anos  
**Contexto:** estudante de formação profissional que alterna aulas teóricas e atividades práticas em oficina. Consulta o sistema principalmente pelo celular.

- **Objetivos:** saber notas e frequência, identificar atividades pendentes, acompanhar competências e pedir ajuda quando necessário.
- **Dores:** informações espalhadas, dúvida sobre o que precisa entregar e receio de expor dificuldades diante da turma.
- **Necessidades:** painel simples, linguagem direta, status compreensíveis e canal de apoio com acesso restrito.
- **Contexto de uso:** celular, intervalos e depois das aulas; conexão pode variar.

### Persona 2 — Professor de prática
**Nome fictício:** Carlos, 45 anos  
**Contexto:** acompanha turmas em ambientes de oficina e precisa registrar presença e avaliar atividades enquanto supervisiona os estudantes.

- **Objetivos:** registrar aula e chamada rapidamente, avaliar entregas com critérios consistentes e identificar estudantes que precisam de intervenção.
- **Dores:** anotações manuais, retrabalho ao consolidar notas e dificuldade de acompanhar a evolução individual.
- **Necessidades:** interface responsiva, ações rápidas, rubricas claras e alertas que expliquem os motivos.
- **Contexto de uso:** tablet ou notebook na oficina, com pouco tempo entre atividades.

### Persona 3 — Coordenadora acadêmica
**Nome fictício:** Marina, 38 anos  
**Contexto:** acompanha várias turmas e precisa de visão consolidada para orientar professores e apoiar decisões pedagógicas.

- **Objetivos:** acompanhar indicadores, localizar situações que exigem atenção e consultar relatórios confiáveis.
- **Dores:** dados dispersos e indicadores sem explicação ou sem possibilidade de rastrear a origem.
- **Necessidades:** filtros por curso/turma, indicadores contextualizados, histórico e permissões adequadas.
- **Contexto de uso:** computador no ambiente administrativo, em análises periódicas.

## 2. Mapa de empatia resumido

| Dimensão | Estudante | Professor | Coordenação |
|---|---|---|---|
| Pensa e sente | Quer evoluir sem ser exposto. | Precisa ganhar tempo sem perder qualidade. | Precisa decidir com dados confiáveis. |
| Vê | Notas, faltas e tarefas. | Turmas, chamada e entregas. | Indicadores de várias turmas. |
| Ouve | Orientações e prazos. | Demandas de alunos e coordenação. | Relatos de docentes e estudantes. |
| Fala e faz | Consulta progresso e solicita apoio. | Registra aulas e avaliações. | Analisa alertas e acompanha ações. |
| Dores | Dúvida e receio de pedir ajuda. | Sobrecarga de registros. | Falta de visão consolidada. |
| Ganhos | Autonomia e clareza. | Agilidade e acompanhamento. | Visibilidade e rastreabilidade. |

## 3. Matriz de perfis (RBAC)

| Ação | ADMIN | COORDINATOR | TEACHER | STUDENT |
|---|---:|---:|---:|---:|
| Administrar usuários e configurações | Sim | Conforme permissão | Não | Não |
| Gerenciar cursos e turmas | Sim | Sim | Consulta atribuída | Não |
| Registrar aulas e frequência | Não por padrão | Consulta/gestão | Turmas atribuídas | Consulta própria |
| Registrar avaliações práticas/notas | Não por padrão | Consulta/gestão | Turmas atribuídas | Consulta própria |
| Consultar dashboard institucional | Sim | Sim | Turmas atribuídas | Não |
| Consultar próprio progresso | Conforme suporte | Conforme suporte | Não | Sim |
| Realizar autoavaliação | Não | Não | Não | Sim |
| Abrir pedido confidencial de apoio | Não | Conforme atribuição | Conforme atribuição | Sim |
| Consultar auditoria | Sim | Conforme autorização | Não | Não |

> A matriz é uma visão funcional. A autorização efetiva deve ser conferida nas dependências de rota e serviços do back-end.

## 4. Jornada do professor — registrar atividade prática

1. O professor autentica-se e acessa a turma atribuída.
2. Consulta as aulas previstas e registra a aula ministrada.
3. Abre a chamada da turma e confere a lista de estudantes.
4. Marca presença, ausência, atraso ou justificativa conforme o caso.
5. Salva a chamada e confere a confirmação do sistema.
6. Acessa a atividade prática vinculada ao módulo.
7. Avalia cada entrega com os critérios/rubricas disponíveis.
8. Registra observações pedagógicas necessárias, respeitando o escopo de privacidade.
9. Consulta indicadores e alertas explicáveis para planejar intervenções.

**Pontos de atenção:** confirmar turma e data antes de salvar; não registrar informação sensível em campos públicos; conferir se a gravação foi concluída.

## 5. Jornada do estudante — consultar progresso e pedir apoio

1. O estudante autentica-se e abre o portal pessoal.
2. Consulta notas, frequência e evolução por módulo.
3. Verifica atividades pendentes, concluídas ou atrasadas.
4. Abre os detalhes de uma atividade e confere critérios e prazo.
5. Realiza a autoavaliação quando houver formulário ativo.
6. Revê suas respostas antes de enviar.
7. Se precisar, abre um pedido de apoio e descreve a dificuldade.
8. Acompanha o status e as mensagens do atendimento.

**Pontos de atenção:** o estudante deve visualizar somente os próprios dados; a confidencialidade deve ser explicada sem prometer anonimato absoluto quando a equipe responsável precisa identificar o solicitante para prestar atendimento.

## 6. Jornada da coordenação — acompanhamento

1. Autentica-se com perfil autorizado.
2. Seleciona curso, turma ou período.
3. Analisa indicadores de frequência, desempenho e atividades.
4. Abre alertas e verifica a justificativa apresentada pelo sistema.
5. Consulta histórico de acompanhamento e encaminha ações aos responsáveis.
6. Gera relatórios apenas para finalidades institucionais autorizadas.

## 7. Validação das personas

Antes de considerar estas personas validadas, recomenda-se realizar entrevistas ou testes de usabilidade com representantes dos três perfis, registrar consentimento quando necessário e atualizar dores, linguagem e prioridades com base nas evidências.
