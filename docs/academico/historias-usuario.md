# Catálogo de histórias de usuário — NEXA

> DOC-004 · Histórias derivadas dos módulos descritos no repositório e dos requisitos em [requisitos.md](./requisitos.md). Cenários são critérios propostos; precisam ser confrontados com a implementação e com o aceite do time.

## Épico 1 — Identidade e acesso

### US-01 — Cadastro
Como usuário, quero criar uma conta com dados válidos para acessar a plataforma.  
**Issue relacionada:** [BE-005 / autenticação](https://github.com/AlmanDMD/NEXA/issues/26)  
**Cenário:** Dado que informei dados válidos, quando envio o cadastro, então o sistema cria a conta sem expor a senha em texto puro.

### US-02 — Login
Como usuário, quero autenticar-me para acessar apenas as funcionalidades do meu perfil.  
**Cenário:** Dado um usuário ativo, quando informo credenciais corretas, então recebo uma sessão válida; com credenciais inválidas, o acesso é recusado.

### US-03 — Controle de acesso
Como administrador, quero que cada papel tenha permissões específicas para proteger dados acadêmicos.  
**Cenário:** Dado um estudante, quando tenta acessar recurso exclusivo de coordenação, então a API responde com acesso negado.

### US-04 — Encerrar sessão
Como usuário, quero encerrar minha sessão para impedir reutilização do refresh token.  
**Cenário:** Dado uma sessão ativa, quando faço logout, então o token de renovação é invalidado.

## Épico 2 — Gestão acadêmica

### US-05 — Consultar cursos
Como coordenador, quero consultar cursos para organizar a oferta acadêmica.  
**Cenário:** Dado que estou autenticado e autorizado, quando consulto cursos, então recebo os registros permitidos com paginação/filtros aplicáveis.

### US-06 — Organizar turmas
Como coordenador, quero criar e consultar turmas vinculadas a cursos para estruturar o período letivo.  
**Cenário:** Dado um curso válido, quando cadastro uma turma com dados obrigatórios, então ela fica vinculada ao curso.

### US-07 — Matricular estudante
Como coordenador, quero matricular estudantes em turmas para manter a relação acadêmica atualizada.  
**Cenário:** Dado estudante e turma válidos, quando crio a matrícula, então o sistema valida as vagas e registra o vínculo.

### US-08 — Alocar docente
Como coordenador, quero associar docentes a turmas e disciplinas para definir responsabilidades.  
**Cenário:** Dado docente, turma e disciplina válidos, quando salvo a alocação, então o vínculo fica disponível para controle de acesso.

## Épico 3 — Diário e frequência

### US-09 — Registrar aula
Como professor, quero registrar uma aula para manter o diário eletrônico atualizado.  
**Cenário:** Dado que sou docente da turma, quando registro data, disciplina e conteúdo, então a aula é persistida.

### US-10 — Fazer chamada
Como professor, quero registrar a frequência em lote para reduzir o tempo de chamada.  
**Issue relacionada:** [FE-022](https://github.com/AlmanDMD/NEXA/issues/133)  
**Cenário:** Dada uma aula e uma lista de estudantes, quando envio os status, então cada registro fica associado à aula e à matrícula correta.

### US-11 — Consultar frequência
Como estudante, quero consultar minha frequência para acompanhar minha situação.  
**Cenário:** Dada minha sessão autenticada, quando consulto frequência, então vejo somente meus próprios registros.

### US-12 — Lançar notas
Como professor, quero registrar notas e recuperações para manter o desempenho atualizado.  
**Cenário:** Dada uma avaliação de turma atribuída, quando envio notas válidas, então o sistema valida os valores e registra o lançamento.

## Épico 4 — Atividades práticas

### US-13 — Criar atividade
Como professor, quero cadastrar uma atividade prática com critérios para orientar a avaliação.  
**Cenário:** Dado um módulo e uma turma válidos, quando cadastro título, prazo e rubricas, então a atividade fica disponível.

### US-14 — Avaliar entrega
Como professor, quero avaliar uma entrega por rubricas para registrar evidências de competência.  
**Cenário:** Dada uma entrega existente, quando atribuo níveis válidos aos critérios, então a avaliação fica associada ao avaliador.

### US-15 — Ver pendências
Como estudante, quero consultar minhas atividades pendentes e atrasadas para organizar meus estudos.  
**Cenário:** Dada minha matrícula ativa, quando consulto tarefas, então vejo somente as minhas e seus estados atuais.

## Épico 5 — Dashboard e diagnóstico

### US-16 — Dashboard docente
Como professor, quero visualizar indicadores da turma para identificar necessidades de acompanhamento.  
**Cenário:** Dada uma turma atribuída, quando abro o dashboard, então vejo indicadores e estudantes dentro do escopo autorizado.

### US-17 — Ficha 360°
Como professor autorizado, quero consultar a visão consolidada de um estudante para compreender seu progresso.  
**Cenário:** Dado um estudante da turma sob minha responsabilidade, quando consulto a ficha, então recebo dados acadêmicos pertinentes sem acessar informações de outras turmas.

### US-18 — Autoavaliação
Como estudante, quero autoavaliar minhas competências para refletir sobre meu desenvolvimento.  
**Cenário:** Dado um formulário ativo, quando envio respostas dentro da escala definida, então elas são associadas à minha identidade e ao formulário.

## Épico 6 — Comunicação e governança

### US-19 — Pedir apoio confidencial
Como estudante, quero solicitar apoio pedagógico em canal restrito para comunicar uma dificuldade com segurança.  
**Cenário:** Dado que estou autenticado, quando abro um pedido, então ele fica visível somente aos perfis autorizados pelo fluxo de atendimento.

### US-20 — Auditar ações sensíveis
Como administrador autorizado, quero consultar registros de auditoria para rastrear operações relevantes.  
**Cenário:** Dada uma ação sensível, quando ela é executada, então o sistema registra ator, ação, entidade e data, sem armazenar segredos em logs.

## Critérios transversais

- Toda operação privada deve validar autenticação, papel e escopo do recurso no servidor.
- Erros devem utilizar respostas HTTP coerentes e mensagens que não revelem segredos.
- Operações de escrita devem validar os dados e preservar integridade referencial.
- Interfaces devem indicar carregamento, sucesso e falha sem depender apenas de cor.
- A implementação final deve ser verificada nos testes e na documentação OpenAPI.

## Rastreabilidade

As histórias estão associadas aos módulos e aos requisitos RF-01 a RF-30. Issues técnicas citadas são exemplos de rastreabilidade direta; os vínculos completos devem ser mantidos no backlog do GitHub.
