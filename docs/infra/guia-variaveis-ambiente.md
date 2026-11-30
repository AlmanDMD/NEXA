# Guia de variáveis de ambiente e segurança

 > DOC-012 · Os exemplos são separados por camada: [raiz](../../.env.example), [back-end](../../backend/.env.example) e [front-end](../../frontend/.env.example). Cada arquivo contém apenas as variáveis consumidas por seu processo.

## 1. Configuração inicial

Na raiz do repositório, copie .env.example para .env. Para executar os processos separadamente, copie também backend/.env.example para backend/.env e frontend/.env.example para frontend/.env. Nunca envie arquivos .env reais ao Git.

Gere segredos fortes individualmente:

~~~bash
openssl rand -hex 32
~~~

Não reutilize o mesmo valor para access token, refresh token e criptografia.

## 2. Variáveis da raiz e infraestrutura

| Variável | Finalidade | Exemplo local atual | Produção |
|---|---|---|---|
| POSTGRES_CONTAINER_NAME | Nome do container PostgreSQL. | nexa-postgres | Definir conforme operação. |
| POSTGRES_HOST | Host do banco. | localhost | Host privado do serviço. |
| POSTGRES_PORT | Porta publicada do banco. | 5432 | Preferir rede privada; não expor publicamente. |
| POSTGRES_USER | Usuário do banco. | nexa_admin | Usuário de menor privilégio. |
| POSTGRES_PASSWORD | Senha do banco. | Placeholder do exemplo | Segredo forte, armazenado em secret manager. |
| POSTGRES_DB | Nome do banco. | nexa_senai_db | Nome definido no ambiente. |
| POSTGRES_TZ | Fuso horário do container. | America/Sao_Paulo | Manter padrão institucional. |
| DATABASE_URL | String de conexão usada por ferramentas de banco. | URL PostgreSQL interpolada | Segredo protegido, sem commit. |
| JWT_ACCESS_SECRET | Assinatura de tokens de acesso. | Placeholder | Obrigatório: segredo forte e exclusivo. |
| JWT_REFRESH_SECRET | Assinatura de tokens de renovação. | Placeholder | Obrigatório: segredo distinto e rotacionável. |
| PEDAGOGICAL_NOTES_AES_KEY | Chave indicada no exemplo raiz para dados pedagógicos. | Placeholder | Confirmar correspondência com a configuração da API antes de produção. |
| CORS_ORIGIN | Origem indicada no exemplo raiz. | http://localhost:5173 | Lista estrita de origens confiáveis. |
| VITE_API_URL | URL da API consumida pelo front-end. | http://localhost:8000/api/v1 | URL HTTPS pública da API. |
| GITHUB_TOKEN | Token para automações GitHub. | Placeholder | Somente se automação exigir; escopo mínimo e rotação. |
| GITHUB_REPO_OWNER, GITHUB_REPO_NAME | Identificação do repositório para automações. | AlmanDMD, NEXA | Configurar conforme repositório. |

## 3. Variáveis específicas do back-end

O código em backend/app/core/config.py carrega configurações por Pydantic Settings. O arquivo de exemplo do back-end contém:

| Variável | Finalidade | Padrão de desenvolvimento no código | Produção |
|---|---|---|---|
| APP_NAME, APP_VERSION | Identificação da API. | NEXA Backend API, 0.1.0 | Definir versão de release. |
| ENVIRONMENT, DEBUG | Ambiente e depuração. | development, true | production, false. |
| HOST, PORT | Interface e porta do servidor. | 127.0.0.1:8000 | Configurar conforme plataforma/contêiner. |
| LOG_LEVEL, LOG_JSON | Nível e formato de logs. | INFO, true | Logs estruturados e sem dados sensíveis. |
| DATABASE_URL | Banco usado pelo SQLAlchemy. | sqlite:///./nexa.db no exemplo backend | URL de banco gerenciada e protegida. |
| BCRYPT_ROUNDS | Custo do hash de senha. | 12 | Definir por avaliação de desempenho/segurança. |
| JWT_ACCESS_SECRET | Segredo do token de acesso. | Placeholder no .env.example | Obrigatório, forte e exclusivo. |
| JWT_REFRESH_SECRET | Segredo do refresh token. | Placeholder no .env.example | Obrigatório, distinto e exclusivo. |
| JWT_ALGORITHM | Algoritmo JWT. | HS256 | Não aceitar algoritmo controlado pelo cliente. |
| ACCESS_TOKEN_EXPIRE_MINUTES | Duração do access token. | 15 | Revisar política de sessão. |
| REFRESH_TOKEN_EXPIRE_DAYS | Duração do refresh token. | 7 | Revisar política de sessão. |
| REFRESH_COOKIE_NAME | Nome do cookie de renovação. | refresh_token | Manter nome padronizado. |
| REFRESH_COOKIE_HTTPONLY | Impede leitura do cookie por JavaScript. | true | Deve permanecer true. |
| REFRESH_COOKIE_SECURE | Restringe cookie a HTTPS. | true | Deve permanecer true. |
| REFRESH_COOKIE_SAMESITE | Política SameSite. | lax | Ajustar ao domínio e fluxo de autenticação. |
| REFRESH_COOKIE_PATH | Caminho do cookie. | / | Restringir quando possível. |
| CORS_ORIGINS | Lista de origens aceitas pela API. | localhost:5173 e 127.0.0.1:5173 | Lista explícita; nunca wildcard com credenciais. |
| CORS_ALLOW_CREDENTIALS | Permite credenciais cross-origin. | true | Habilitar apenas se necessário. |
| CORS_ALLOW_METHODS, CORS_ALLOW_HEADERS | Métodos e headers permitidos. | * no exemplo | Restringir ao necessário. |

### Variáveis públicas do front-end

| Variável | Finalidade | Padrão local | Produção |
|---|---|---|---|
| VITE_API_URL | URL base da API utilizada pelo Vite. | http://localhost:8000/api/v1 | URL HTTPS pública da API; não deve conter credenciais. |

O front-end possui um arquivo próprio porque o Vite carrega variáveis a partir da raiz do pacote front-end. O valor também aparece no exemplo raiz para referência do monorepo.

## 4. Divergências que exigem sincronização técnica

- O exemplo raiz usa CORS_ORIGIN, enquanto a configuração FastAPI lê CORS_ORIGINS.
- O exemplo raiz usa PEDAGOGICAL_NOTES_AES_KEY, enquanto a configuração da API deve ser conferida com PEDAGOGICAL_NOTE_ENCRYPTION_KEY (ver backend/app/core/config.py).
- COOKIE_SECRET aparece em requisitos/documentação antiga, mas não consta na classe Settings atual.
- O back-end usa SQLite como valor local de referência em backend/.env.example; o ambiente PostgreSQL do monorepo é configurado separadamente na raiz.

Não renomeie variáveis isoladamente sem alterar o código e os arquivos de exemplo correspondentes. Antes de deploy, a equipe deve decidir uma nomenclatura canônica e validar a conexão real entre API e banco.

## 5. Boas práticas

1. Versione somente arquivos .env.example sem credenciais válidas.
2. Nunca compartilhe tokens, senhas, chaves privadas ou dumps com dados pessoais.
3. Use segredos diferentes por ambiente e por finalidade.
4. Em caso de exposição, revogue o token/chave, gere um novo, atualize o secret store e invalide sessões derivadas quando aplicável.
5. Restrinja permissões do token GitHub ao repositório e às ações necessárias.
6. Variáveis VITE_* são incorporadas ao código entregue ao navegador; nunca coloque segredos nelas.
7. Registre alterações de segredos sem registrar o valor secreto.

## 6. Rotação em caso de incidente

- Identificar qual variável foi exposta e quais serviços a utilizam.
- Gerar novo valor criptograficamente aleatório.
- Atualizar o gerenciador de segredos e reiniciar/implantar os serviços.
- Revogar tokens/sessões anteriores quando tecnicamente aplicável.
- Verificar logs e histórico do repositório; remover o segredo do histórico não substitui a rotação.
- Registrar incidente, impacto, medidas e responsáveis.

## 7. Referências

- [Exemplo raiz](../../.env.example)
- [Exemplo do back-end](../../backend/.env.example)
- [Configuração FastAPI](../../backend/app/core/config.py)
- [Configuração Docker](../../docker-compose.yml)
