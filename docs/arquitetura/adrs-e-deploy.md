# ADRs e guia de deploy — NEXA

> **DOC-018** · As decisões abaixo descrevem a arquitetura identificada no código atual. A descrição antiga da issue menciona Node/Fastify/Zod; o back-end versionado atualmente utiliza Python/FastAPI/Pydantic/SQLAlchemy. Este documento registra o estado real do repositório, não a stack originalmente planejada.

## ADR-001 — React 19, Vite e Tailwind CSS 4

**Status:** Aceita no estado atual do repositório.

### Contexto
A interface precisa oferecer navegação por perfis, componentes reutilizáveis e desenvolvimento local rápido.

### Decisão
Utilizar React 19, JavaScript/JSX, Vite 8 e Tailwind CSS 4, conforme `frontend/package.json`.

### Consequências positivas
- Componentização e composição de telas.
- Desenvolvimento e build por Vite.
- Estilização utilitária e configuração integrada ao front-end.

### Limitações
- O bundle entregue ao navegador é público; segredos não podem usar prefixo `VITE_`.
- A experiência depende de testes de acessibilidade e navegadores reais.

## ADR-002 — Python 3.12+, FastAPI, Pydantic e SQLAlchemy

**Status:** Aceita no estado atual do repositório.

### Contexto
A API precisa validar contratos, organizar regras de negócio e disponibilizar documentação interativa.

### Decisão
Utilizar Python 3.12+, FastAPI, Pydantic 2, Uvicorn e SQLAlchemy 2, com camadas de routers, services, repositories, models e schemas.

### Consequências positivas
- Validação tipada de entradas e respostas.
- Geração OpenAPI/Swagger integrada.
- Separação de responsabilidades na API.

### Limitações
- Exige ambiente Python e gerenciamento de dependências próprio.
- A conexão real depende de driver, URL e banco configurados; o exemplo local do back-end usa SQLite.

## ADR-003 — PostgreSQL 16, Prisma e migrations SQL

**Status:** Aceita no estado atual do repositório.

### Contexto
A persistência precisa suportar integridade relacional, histórico de migrations e consultas analíticas.

### Decisão
Documentar PostgreSQL 16 como banco principal do monorepo, manter schema Prisma e migrations SQL versionadas. A API também contém camada SQLAlchemy; os dois mecanismos devem permanecer sincronizados.

### Consequências positivas
- Modelo relacional explícito.
- Evolução do schema rastreável.
- Suporte a consultas e views analíticas.

### Limitações
- Há dois mecanismos de acesso/modelagem que exigem disciplina de sincronização.
- Não presumir que toda configuração local da API usa PostgreSQL: `backend/.env.example` indica SQLite.

## ADR-004 — JWT e refresh token em cookie HttpOnly

**Status:** Aceita no estado atual do back-end.

### Contexto
A API precisa autenticar clientes e permitir renovação de sessão sem expor o refresh token ao JavaScript.

### Decisão
Usar access token JWT e refresh token em cookie HttpOnly, com parâmetros de cookie e segredos configurados por ambiente.

### Consequências positivas
- Separação entre token de acesso e renovação.
- Redução de exposição do refresh token ao JavaScript.
- Possibilidade de rotação e revogação.

### Limitações
- Cookies exigem configuração correta de Secure, SameSite, domínio, CORS e HTTPS.
- A segurança depende de rotação, armazenamento de segredos e proteção contra CSRF conforme o desenho de implantação.

## ADR-005 — Diagnóstico explicável baseado em regras

**Status:** Diretriz de produto a validar com a equipe.

### Contexto
Alertas acadêmicos precisam ser compreensíveis e revisáveis por docentes.

### Decisão
Priorizar regras explícitas e fatores rastreáveis em vez de uma decisão opaca de IA. O sistema deve apresentar evidências, contexto e limitações.

### Consequências positivas
- Maior transparência pedagógica.
- Possibilidade de revisão humana.
- Facilidade de explicar por que um alerta foi gerado.

### Limitações
- Regras podem simplificar situações complexas.
- Limiares precisam de validação pedagógica e monitoramento de vieses.

## Guia de deploy

### 1. Preparação

- Defina ambiente de homologação/produção.
- Disponibilize PostgreSQL 16 e política de backup.
- Configure segredos em secret manager; não copie valores de exemplo.
- Restrinja CORS às origens institucionais.
- Planeje HTTPS/TLS e monitoramento.

### 2. Banco de dados

1. Configure variáveis de conexão e credenciais.
2. Execute migrations aprovadas.
3. Verifique integridade e seeds somente se aplicável ao ambiente.
4. Não exponha a porta 5432 publicamente.
5. Teste backup e restauração antes de liberar dados reais.

### 3. Back-end

```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Em produção, use um servidor/process manager apropriado, configure `DEBUG=false`, segredos fortes, logs sem dados sensíveis e health checks. A linha de comando acima é uma referência mínima; dimensionamento, workers e proxy devem ser definidos conforme a infraestrutura.

### 4. Front-end

```bash
cd frontend
npm ci
npm run build
```

Publique o conteúdo de build em servidor estático ou CDN institucional. Configure `VITE_API_URL` antes do build. Lembre-se de que variáveis VITE são públicas.

### 5. HTTPS, CORS e publicação

- Termine TLS em proxy reverso ou plataforma gerenciada.
- Redirecione HTTP para HTTPS.
- Configure cookies Secure e política SameSite compatível com a topologia.
- Permita somente origens front-end aprovadas em CORS.
- Não publique Swagger em produção sem avaliar exposição e autenticação.
- Mantenha PostgreSQL em rede privada.
- Armazene logs e backups em locais com acesso controlado.

### 6. Pós-deploy

- Verifique `/health`, login, renovação e logout.
- Execute smoke tests de leitura e escrita com contas de teste.
- Confirme RBAC e isolamento entre estudantes.
- Verifique logs, backup e alarmes.
- Registre commit, data, responsável e rollback.

## Referências

- [C4](../diagramas/arquitetura-c4.md)
- [Setup local](../infra/setup-local.md)
- [Variáveis de ambiente](../infra/guia-variaveis-ambiente.md)
- [README do back-end](../../backend/README.md)
- [README do front-end](../../frontend/README.md)
- [README do banco](../../BancoNexa/README.md)
