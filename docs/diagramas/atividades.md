# Diagramas de atividades — fluxos críticos

> DOC-006 · Modelagem dos fluxos de chamada rápida e avaliação prática. Os diagramas representam o comportamento esperado; exceções específicas devem ser conferidas com as regras de domínio do back-end.

## 1. Chamada rápida

~~~mermaid
flowchart TB
  subgraph U["Usuário — Professor"]
    A([Início]) --> B[Selecionar turma e aula]
    B --> C[Conferir estudantes]
    C --> D[Marcar status de cada estudante]
    D --> E[Revisar chamada]
    E --> F{Dados corretos?}
    F -- Não --> D
    F -- Sim --> G[Enviar chamada]
  end
  subgraph FE["Frontend"]
    G --> H[Validar campos e enviar requisição]
    H --> I{Resposta recebida?}
    I -- Erro --> J[Exibir mensagem e permitir correção]
  end
  subgraph BE["Backend"]
    I -- Sim --> K[Validar sessão, papel e vínculo com turma]
    K --> L{Professor autorizado?}
    L -- Não --> M[Retornar 403]
    L -- Sim --> N[Validar aula, matrícula e status]
    N --> O{Registro válido?}
    O -- Não --> P[Retornar erro de validação]
    O -- Sim --> Q[Persistir registros de frequência]
    Q --> R[Recalcular frequência da matrícula]
  end
  subgraph DB["Banco de dados"]
    R --> S[(attendance_records)]
    S --> T[(enrollments)]
  end
  T --> V[Retornar confirmação]
  J --> D
  M --> W[Informar acesso negado]
  P --> X[Informar dados inválidos]
  V --> Y([Fim])
~~~

### Regras e exceções

- O docente deve atuar somente em turma/disciplina atribuída.
- Os estados de frequência previstos no domínio incluem PRESENT, ABSENT, LATE e JUSTIFIED.
- Atraso e falta justificada devem ser registrados com o estado correspondente; justificativa textual só deve ser armazenada quando necessária.
- Se a gravação falhar, a interface deve informar que a chamada não foi confirmada e permitir nova tentativa sem duplicar registros.
- A API documenta a gravação em lote em POST /api/v1/lessons/{lesson_id}/attendance.

## 2. Avaliação de atividade prática

~~~mermaid
flowchart TB
  subgraph U["Usuário — Professor"]
    A([Início]) --> B[Selecionar turma, módulo e atividade]
    B --> C[Consultar entregas e rubricas]
    C --> D[Selecionar estudante e entrega]
    D --> E[Avaliar cada critério]
    E --> F[Registrar observação pedagógica pertinente]
    F --> G[Revisar avaliação]
    G --> H{Critérios preenchidos?}
    H -- Não --> E
    H -- Sim --> I[Enviar avaliação]
  end
  subgraph FE["Frontend"]
    I --> J[Validar escala e campos obrigatórios]
    J --> K[Enviar requisição]
  end
  subgraph BE["Backend"]
    K --> L[Validar autenticação e vínculo docente]
    L --> M{Autorizado?}
    M -- Não --> N[Retornar 403]
    M -- Sim --> O[Validar entrega, critérios e limites]
    O --> P{Dados válidos?}
    P -- Não --> Q[Retornar 422]
    P -- Sim --> R[Calcular pontuação conforme pesos configurados]
    R --> S[Persistir avaliação e evidência]
  end
  subgraph DB["Banco de dados"]
    S --> T[(submission_evaluations)]
    T --> V[(task_submissions)]
    T --> W[(skill_evidences, quando aplicável)]
  end
  V --> X[Retornar resultado]
  X --> Y([Fim])
~~~

### Critérios de avaliação e tolerância

- Os critérios e seus pesos são definidos na atividade; o professor não deve inventar uma escala diferente da configurada.
- O nível alcançado deve respeitar o intervalo permitido pelo modelo de domínio.
- A tolerância de medidas deve ser definida por critério técnico/rubrica da atividade. Não há uma tolerância universal codificada neste documento.
- A aprovação deve resultar da pontuação e dos níveis mínimos configurados, não de uma decisão automática sem explicação.

## 3. Responsabilidades por camada

| Camada | Responsabilidade |
|---|---|
| Usuário | Selecionar contexto, preencher e revisar dados. |
| Frontend | Validar formato, apresentar feedback e evitar envios repetidos. |
| Backend | Autenticar, autorizar, validar regras de negócio e executar transações. |
| Banco | Garantir integridade referencial e persistir registros relacionados. |

## 4. Referências

- [OpenAPI](../api/openapi.json)
- [Especificação de requisitos](../academico/requisitos.md)
- [Dicionário de dados](../banco/dicionario-dados.md)
