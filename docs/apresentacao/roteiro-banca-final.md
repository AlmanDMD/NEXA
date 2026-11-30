# Roteiro da banca final — NEXA

> **DOC-019** · Roteiro de referência para apresentação de aproximadamente 10 minutos. Os dados de desempenho, resultados de testes e demonstração devem ser substituídos por evidências reais do ambiente final. O ensaio com toda a equipe ainda é necessário para concluir o aceite.

## 1. Objetivo e mensagem central

Apresentar o NEXA como uma plataforma de acompanhamento acadêmico que organiza dados de cursos, turmas, frequência, avaliações e competências práticas, apoiando professores, estudantes e coordenação com indicadores e comunicação estruturada.

## 2. Estrutura de slides

| Slide | Tempo | Conteúdo | Mensagem principal |
|---|---:|---|---|
| 1. Abertura | 0:30 | Nome NEXA, problema e equipe | O projeto conecta acompanhamento acadêmico e formação prática. |
| 2. Problema | 1:00 | Dados dispersos, acompanhamento manual e dificuldade de identificar necessidades | A informação precisa ser organizada e contextualizada. |
| 3. Objetivo e público-alvo | 0:45 | Estudante, professor e coordenação | Cada perfil precisa de uma visão adequada. |
| 4. Solução e módulos | 1:00 | Diário, portal, dashboard, atividades e comunicação | O NEXA reúne fluxos acadêmicos em uma plataforma. |
| 5. Arquitetura | 0:45 | React/Vite, FastAPI, PostgreSQL, Prisma/migrations | A arquitetura separa interface, API e persistência. |
| 6. Diferenciais pedagógicos | 1:00 | Dashboard híbrido, autonomia, diagnóstico explicável e canal confidencial | Indicadores devem apoiar, não substituir, a decisão humana. |
| 7. Demonstração docente | 1:15 | Turma, chamada, atividade e alertas | O professor acompanha e registra evidências. |
| 8. Demonstração estudante | 1:00 | Painel, notas, autoavaliação e pedido de ajuda | O estudante acompanha o próprio percurso. |
| 9. Qualidade e segurança | 0:45 | Testes, RBAC, LGPD, backup | Segurança e qualidade precisam de evidências verificáveis. |
| 10. Resultados, limites e próximos passos | 1:00 | Resultados medidos, limitações, melhorias | A equipe reconhece o que foi validado e o que falta evoluir. |
| 11. Encerramento | 0:20 | Síntese e agradecimento | O NEXA apoia decisões pedagógicas mais informadas. |

**Total previsto:** 9 minutos e 20 segundos, reservando aproximadamente 40 segundos para transições e imprevistos.

## 3. Roteiro de demonstração ao vivo

### Preparação antes da banca
- Abrir o ambiente de homologação e confirmar conectividade.
- Usar contas sintéticas de professor, estudante e coordenação.
- Preparar turma e registros de demonstração sem dados pessoais reais.
- Confirmar que notas, frequência e atividades exibidas são dados fictícios.
- Deixar abas do painel docente e do portal do aluno prontas.
- Ter capturas de tela ou vídeo curto como plano de contingência.

### Fluxo docente (aprox. 2 minutos)
1. Entrar com perfil docente.
2. Mostrar dashboard e indicadores da turma.
3. Abrir uma turma e consultar estudantes.
4. Acessar Diário & Oficina e demonstrar o fluxo de chamada/avaliação disponível.
5. Abrir um alerta e explicar os fatores que o compõem.

### Fluxo do estudante (aprox. 2 minutos)
1. Entrar com perfil de estudante.
2. Mostrar painel de desempenho e boletim.
3. Abrir autoavaliação e explicar escala/competências.
4. Mostrar mural e solicitação confidencial de apoio.

### Fechamento técnico (aprox. 1 minuto)
1. Mostrar Swagger/OpenAPI.
2. Explicar autenticação e controle de acesso.
3. Mostrar a documentação de backup, migrations e testes.
4. Informar somente métricas que tenham sido realmente medidas.

## 4. Os quatro pilares

1. **Dashboard Híbrido:** reúne indicadores acadêmicos e contexto para apoiar o professor.
2. **Portal de Autonomia:** permite ao estudante acompanhar seu progresso, pendências e resultados.
3. **Autoavaliação e Diagnóstico Explicável:** compara percepções e evidências, tornando diferenças discutíveis e revisáveis.
4. **Canal Confidencial:** organiza pedidos de apoio com escopo de acesso restrito.

## 5. FAQ técnico da banca

**Por que separar front-end, back-end e banco?**  
Para separar apresentação, regras de negócio e persistência, permitindo evolução e testes por camada.

**Qual é a stack atual?**  
React 19, Vite e Tailwind CSS 4 no front-end; Python 3.12+, FastAPI, Pydantic e SQLAlchemy no back-end; PostgreSQL 16, Prisma e migrations SQL na camada de dados.

**Por que o diagnóstico é explicável?**  
Porque os fatores que originam alertas devem ser compreensíveis e passíveis de revisão docente. O indicador não substitui avaliação humana.

**Como são protegidos os dados?**  
Com autenticação, controle de acesso por papéis, proteção de credenciais, escopo de dados e controles de auditoria. A eficácia precisa ser demonstrada por testes.

**Como o sistema lida com privacidade?**  
O projeto prevê acesso mínimo, proteção de pedidos de ajuda e observações restritas, retenção e anonimização. A instituição precisa aprovar bases legais, prazos e avisos de privacidade.

**Os testes foram todos executados?**  
Responder com o relatório de execução atualizado. Não afirmar cobertura ou aprovação sem apresentar logs e evidências.

**O sistema está pronto para produção?**  
Responder conforme o ambiente realmente implantado, os testes de segurança, o restore validado, o monitoramento e a aprovação institucional. A documentação, isoladamente, não comprova prontidão.

## 6. Plano de contingência

- Se a internet falhar, usar ambiente local previamente preparado.
- Se a API cair, apresentar capturas ou vídeo gravado e explicar que se trata de contingência.
- Se houver erro em um fluxo, não improvisar dados: registrar o problema e seguir para o próximo ponto.
- Não expor credenciais, tokens, dados pessoais ou informações reais de estudantes.

## 7. Checklist de ensaio

- [ ] Slides revisados pela equipe.
- [ ] Cada integrante sabe sua fala e tempo.
- [ ] Contas e dados sintéticos preparados.
- [ ] Fluxos docente e estudante ensaiados.
- [ ] Ambiente de demonstração validado.
- [ ] Plano de contingência testado.
- [ ] Métricas e resultados confirmados por evidência.
