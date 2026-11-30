# Front-end — NEXA

O front-end do NEXA é a aplicação web responsável pela apresentação das informações acadêmicas e pela interação dos perfis de estudante, professor e coordenação com os recursos do sistema.

## Tecnologias

| Tecnologia | Aplicação |
|---|---|
| React 19 | Componentização e construção da interface. |
| JavaScript / JSX | Implementação dos componentes e fluxos da aplicação. |
| Vite 8 | Ferramenta de desenvolvimento e build. |
| Tailwind CSS 4 | Estilização da interface. |
| Oxlint | Análise estática do código. |

As dependências e scripts estão definidos em [package.json](./package.json).

## Organização interna

~~~text
frontend/
├── public/             # Recursos estáticos
├── src/
│   ├── components/     # Componentes reutilizáveis
│   ├── context/        # Estado compartilhado da aplicação
│   ├── data/           # Dados de referência e demonstração
│   ├── hooks/          # Hooks personalizados
│   ├── lib/            # Bibliotecas e utilitários de interface
│   ├── pages/          # Páginas e telas
│   ├── services/       # Clientes e serviços de comunicação
│   ├── utils/          # Funções auxiliares
│   ├── App.jsx         # Composição principal e rotas
│   ├── main.jsx        # Entrada da aplicação
│   └── index.css       # Estilos globais
├── e2e/                # Recursos de validação ponta a ponta
├── scripts/            # Scripts de validação
├── index.html
├── package.json
└── vite.config.js
~~~

## Áreas funcionais

### Área do professor

- Painel de indicadores e acompanhamento das turmas.
- Consulta de estudantes e informações acadêmicas.
- Gestão de turmas e disciplinas.
- Diário eletrônico, frequência e avaliações.
- Registro e avaliação de atividades práticas.
- Alertas, relatórios e acompanhamento de desempenho.
- Comunicação por avisos e solicitações de apoio.

### Área do estudante

- Painel individual de acompanhamento.
- Consulta de notas, frequência e progresso.
- Visualização de tarefas pendentes e concluídas.
- Autoavaliação de competências práticas.
- Consulta de conquistas e marcos de aprendizagem.
- Mural de avisos e solicitação de apoio pedagógico.

## Comunicação com a API

A comunicação HTTP está centralizada em `src/services/api.js`. A URL base é definida pela variável `VITE_API_URL`, com valor de referência no código para o serviço local.

O front-end consome endpoints da API NEXA organizados sob o prefixo versionado `/api/v1`. A especificação dos contratos está disponível em [OpenAPI](../docs/api/openapi.json).

## Configuração de ambiente

| Variável | Finalidade |
|---|---|
| `VITE_API_URL` | Endereço base da API utilizada pela interface. |

Variáveis com prefixo `VITE_` são disponibilizadas no código executado pelo navegador. Portanto, não devem conter senhas, tokens privados, chaves criptográficas ou credenciais de serviços.

## Estado e integração

O estado compartilhado da interface está organizado em `src/context/`. A aplicação também contém dados de referência e demonstração em `src/data/`.

A presença de uma tela ou serviço no front-end não implica, isoladamente, persistência no banco ou integração completa com um endpoint. O nível de integração deve ser considerado conforme os serviços e fluxos implementados.

## Qualidade

Os scripts de build, análise estática e validação estão definidos em [package.json](./package.json):

| Script | Finalidade |
|---|---|
| `dev` | Ambiente de desenvolvimento Vite. |
| `build` | Geração dos artefatos de produção. |
| `preview` | Pré-visualização da build. |
| `lint` | Análise estática com Oxlint. |
| `test` / `test:e2e` | Execução do script de validação E2E configurado. |

---
