# Front-end — NEXA

O front-end é a interface web do NEXA. Apresenta as áreas de acompanhamento acadêmico para professores e estudantes, reunindo informações sobre turmas, frequência, avaliações, atividades práticas e evolução dos alunos.

## Tecnologias utilizadas

- **React 19** — construção da interface por componentes.
- **JavaScript (JSX)** — linguagem utilizada no código.
- **Vite 8** — servidor de desenvolvimento e ferramenta de build.
- **Tailwind CSS 4** — estilização.
- **Oxlint** — análise estática e padronização.

## Estrutura de pastas

~~~text
frontend/
├── public/             # Arquivos estáticos
├── src/
│   ├── components/     # Componentes reutilizáveis
│   ├── context/        # Contexto e estado compartilhado
│   ├── data/           # Dados demonstrativos
│   ├── hooks/          # Hooks auxiliares
│   ├── lib/            # Roteamento, ícones e utilitários
│   ├── pages/          # Páginas e telas do sistema
│   ├── services/       # Comunicação com serviços e API
│   ├── utils/          # Funções auxiliares
│   ├── App.jsx         # Componente principal e rotas
│   ├── main.jsx        # Ponto de entrada
│   └── index.css       # Estilos globais
├── e2e/                # Arquivos de apoio a testes E2E
├── scripts/            # Scripts de validação
├── index.html
├── package.json
└── vite.config.js
~~~

## Áreas da aplicação

### Visão do professor

- Dashboard com indicadores gerais da turma.
- Consulta e acompanhamento de estudantes.
- Gestão de turmas e disciplinas.
- Diário de classe e chamada rápida.
- Acompanhamento de atividades práticas de oficina.
- Análise de desempenho e frequência.
- Alertas acadêmicos.
- Mural, pedidos de ajuda e relatórios.
- Configurações e opções relacionadas à privacidade.

### Portal do aluno

- Painel de desempenho individual.
- Consulta de notas e boletim.
- Acompanhamento de frequência.
- Autoavaliação de competências.
- Visualização de conquistas.
- Mural de avisos e solicitação de ajuda.

## Executar localmente

Na pasta frontend:

~~~bash
npm install
npm run dev
~~~

A aplicação será disponibilizada, por padrão, em [http://localhost:5173](http://localhost:5173).

## Configuração da API

O cliente HTTP está em src/services/api.js. O endereço base pode ser definido pela variável VITE_API_URL.

Crie um arquivo .env na pasta frontend:

~~~env
VITE_API_URL=http://127.0.0.1:8000
~~~

Se a variável não estiver definida, o cliente utiliza http://127.0.0.1:8000 como endereço padrão.

A API está na pasta [backend](../backend/README.md). Consulte seu README para iniciar o servidor e acessar a documentação Swagger.

## Scripts disponíveis

Execute os comandos dentro de frontend/:

| Comando | Finalidade |
|---|---|
| npm install | Instala as dependências. |
| npm run dev | Inicia o servidor de desenvolvimento. |
| npm run build | Gera os arquivos para produção. |
| npm run preview | Pré-visualiza a build. |
| npm run lint | Executa o Oxlint. |
| npm run test | Executa o script de validação configurado. |
| npm run test:e2e | Executa o script de validação E2E configurado. |

## Integração e dados demonstrativos

O projeto possui um cliente HTTP em src/services/api.js e serviços específicos para algumas áreas. Parte da interface utiliza dados demonstrativos e estado mantido no contexto React (src/context/AcademicContext.jsx).

Por isso, nem toda interação visual representa necessariamente uma operação persistida no banco de dados. A integração entre telas e endpoints deve ser conferida conforme cada funcionalidade implementada.

---
