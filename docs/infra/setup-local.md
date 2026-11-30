# Manual de instalação e configuração local

> DOC-010 · Este guia descreve os componentes existentes no repositório. A execução integral deve ser validada em uma máquina limpa; não declaramos que o tempo de setup de 10 minutos foi medido.

## 1. Pré-requisitos

- Git.
- Node.js 20 ou superior e npm.
- Docker Desktop (Windows/macOS) ou Docker Engine + Docker Compose (Linux).
- Python 3.12 ou superior para o back-end.
- Terminal PowerShell, Bash ou equivalente.

## 2. Clonar o repositório

~~~bash
git clone https://github.com/AlmanDMD/NEXA.git
cd NEXA
~~~

## 3. Configurar variáveis de ambiente

Copie o arquivo de exemplo da raiz:

**Linux/macOS**
~~~bash
cp .env.example .env
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env
~~~

**Windows PowerShell**
~~~powershell
Copy-Item .env.example .env
Copy-Item backend/.env.example backend/.env
Copy-Item frontend/.env.example frontend/.env
~~~

Revise as credenciais locais e gere segredos próprios conforme [Guia de variáveis de ambiente](./guia-variaveis-ambiente.md). Para executar os processos separadamente, copie também backend/.env.example para backend/.env e frontend/.env.example para frontend/.env.

## 4. Subir o PostgreSQL

Na raiz:

~~~bash
npm run db:up
docker compose ps
~~~

O serviço utiliza PostgreSQL 16 Alpine, porta padrão 5432, volume persistente nexa_postgres_data e healthcheck pg_isready.

Para acompanhar logs:

~~~bash
npm run db:logs
~~~

## 5. Aplicar migrations e validar banco

~~~bash
npm run db:migrate
npm run db:generate
npm run db:check
npm run db:verify
~~~

A execução depende do Docker estar ativo e das variáveis do arquivo .env. Os scripts de banco estão no package.json da raiz.

Para carregar dados de demonstração, consulte o script de seed e confirme o ambiente antes de executar:

~~~bash
npm run db:seed
~~~

Não execute seeds em banco de produção sem autorização e backup.

## 6. Executar o back-end

~~~bash
cd backend
python -m venv .venv
~~~

Ative o ambiente virtual:

**Windows PowerShell**
~~~powershell
.venv\Scripts\Activate.ps1
~~~

**Linux/macOS**
~~~bash
source .venv/bin/activate
~~~

Instale dependências:

~~~bash
pip install -r requirements.txt
~~~

Inicie a API:

~~~bash
uvicorn app.main:app --reload
~~~

A API local usa a porta configurada em backend/.env (padrão 8000). Consulte:

- Health check: http://127.0.0.1:8000/health
- Swagger UI: http://127.0.0.1:8000/docs
- ReDoc: http://127.0.0.1:8000/redoc
- OpenAPI JSON: http://127.0.0.1:8000/openapi.json

## 7. Executar o front-end

Em outro terminal:

~~~bash
cd frontend
npm install
npm run dev
~~~

O Vite informa o endereço local, normalmente http://localhost:5173. Configure VITE_API_URL para apontar à API, por exemplo http://localhost:8000/api/v1.

## 8. Verificações

Back-end:

~~~bash
cd backend
pytest
~~~

Front-end:

~~~bash
cd frontend
npm run lint
npm run build
npm run test
~~~

Banco:

~~~bash
cd ..
npm run db:validate
~~~

Os comandos acima são instruções reproduzíveis; o resultado deve ser registrado pela pessoa que executar o ambiente. Este documento não afirma que todos os testes foram executados nesta revisão.

## 9. Encerrar ambiente

Na raiz:

~~~bash
npm run db:down
~~~

O comando interrompe o serviço sem remover o volume persistente. Para remover volumes, faça isso somente após confirmar que os dados podem ser descartados.

## 10. Problemas comuns

| Problema | Verificação / solução |
|---|---|
| Porta 5432 ocupada | Verifique outro PostgreSQL/container e ajuste POSTGRES_PORT no .env. |
| Docker não inicia | Abra o Docker Desktop/Engine e confirme docker info. |
| API não conecta ao banco | Confira DATABASE_URL, host, porta, usuário, senha e se o container está saudável. |
| Erro de dependência Python | Ative o ambiente virtual e instale backend/requirements.txt. |
| Front-end não alcança a API | Confira VITE_API_URL, CORS e se a API está ativa. |
| Variáveis não atualizam | Reinicie o processo depois de alterar o arquivo .env. |

## 11. Scripts disponíveis

| Script raiz | Finalidade |
|---|---|
| db:up, db:down, db:logs | Ciclo de vida e logs do PostgreSQL. |
| db:migrate, db:generate, db:seed | Migrations, geração e carga inicial. |
| db:check, db:verify, db:validate | Conexão e validação de integridade. |
| db:backup, db:restore | Backup e restauração. |
| db:lgpd-anonymize | Rotina de anonimização; requer revisão e autorização. |

Confira sempre o package.json e os arquivos de scripts para a versão mais recente.
