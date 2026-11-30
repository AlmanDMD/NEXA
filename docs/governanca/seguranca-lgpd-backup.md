# Segurança, privacidade, LGPD e continuidade — NEXA

> **DOC-017** · Documento técnico de referência. Não constitui parecer jurídico, certificação de conformidade ou comprovação de que todos os controles foram auditados em produção. A instituição deve definir controlador, operadores, bases legais, prazos e canal de atendimento aos titulares.

## 1. Princípios de tratamento

O tratamento de dados acadêmicos deve observar finalidade, adequação, necessidade, transparência, segurança, prevenção e responsabilização. O acesso deve ser limitado ao papel e à necessidade funcional do usuário.

Dados de estudantes, frequência, desempenho, autoavaliação, pedidos de ajuda e observações pedagógicas podem conter informações pessoais ou sensíveis no contexto educacional. Evite coletar dados além do necessário e não utilize dados reais em ambientes de desenvolvimento.

## 2. Controles técnicos identificados

| Área | Controle / artefato | Observação |
|---|---|---|
| Autenticação | JWT access token e refresh cookie HttpOnly | Configuração deve ser segura em HTTPS e validada por ambiente. |
| Senhas | Bcrypt | A configuração atual declara `BCRYPT_ROUNDS`; nunca armazenar senha em texto puro. |
| Autorização | Papéis ADMIN, COORDINATOR, TEACHER e STUDENT | Toda autorização deve ser validada no back-end, inclusive o escopo por turma/aluno. |
| CORS | `CORS_ORIGINS` | Em produção, permitir apenas origens institucionais aprovadas. |
| Observações restritas | Campo/fluxo de notas pedagógicas protegidas | Revisar permissões, chave criptográfica e logs antes do uso com dados reais. |
| Auditoria | `audit_logs` e rotas de consulta restrita | Logs não devem armazenar senha, token ou conteúdo pessoal desnecessário. |
| Retenção | DB-049 | O projeto contém política técnica de retenção e anonimização; o prazo precisa de aprovação institucional/jurídica. |
| Backup | DB-048 | Scripts com dump, checksum SHA-256 e rotação de backups. |

### Rastreabilidade com requisitos não funcionais

| Requisito | Controle documentado / artefato | Evidência necessária para aceite |
|---|---|---|
| RNF-04 — Hash de senha | Bcrypt e parâmetro `BCRYPT_ROUNDS` em `backend/app/core/config.py`. | Inspeção da persistência e teste que confirme ausência de senha em texto puro. |
| RNF-05 — Autenticação e autorização no servidor | JWT, dependências FastAPI e RBAC por papel. | Testes 401/403 e revisão das rotas protegidas. |
| RNF-06 — Refresh protegido | Cookie HttpOnly com Secure/SameSite configuráveis e rotação/revogação descritas no fluxo de autenticação. | Testar rotação, logout e tentativa de reutilização do token antigo. |
| RNF-07 — Segredos por ambiente | `.env.example` por camada e guia de variáveis. | Verificar que nenhum segredo real está versionado e que produção usa secret manager. |
| RNF-08 — HTTPS e CORS restrito | Guia de deploy e configuração `CORS_ORIGINS`. | Testar HTTPS e rejeição de origem não autorizada em homologação. |
| RNF-09 — Isolamento de dados / IDOR | Escopo por papel e por turma/estudante. | Testes cruzados com duas contas STUDENT e contas docentes de turmas distintas. |
| RNF-10 — Pedidos e notas restritos | Rotas de pedidos de ajuda, observações pedagógicas, RBAC e auditoria. | Testar leitura por perfil não autorizado e revisar trilha de auditoria. |
| RNF-11 — Finalidade, retenção e descarte | DB-049, política de anonimização e checklist institucional deste documento. | Aprovação de bases legais, prazos e procedimento pelo responsável institucional. |

## 3. Acesso e confidencialidade

- ADMIN: administração e governança, com auditoria de ações sensíveis.
- COORDINATOR: acesso acadêmico autorizado conforme atribuições.
- TEACHER: acesso aos estudantes, turmas e observações dentro do escopo docente.
- STUDENT: acesso aos próprios dados e aos próprios pedidos de apoio.

A matriz é uma diretriz funcional. A política efetiva deve ser conferida nas dependências de autorização e nos testes de IDOR. Não assuma que ocultar um botão no front-end protege o recurso.

Pedidos de ajuda confidenciais e observações pedagógicas devem ter leitura restrita, trilha de auditoria e compartilhamento mínimo. A confidencialidade não significa anonimato absoluto: os limites de acesso e as situações de encaminhamento institucional precisam ser informados ao titular.

## 4. Retenção e anonimização

O projeto contém o artefato [DB-049 — Retenção e anonimização](../../BancoNexa/49-politicas-retencao-anonimizacao-lgpd.md), com rotina SQL/CLI para anonimização e política técnica padrão de cinco anos.

Esse prazo é uma configuração descrita no projeto, não uma regra legal universal. A instituição deve aprovar o prazo por categoria documental, finalidade e obrigação legal. Solicitações de titulares devem ser avaliadas pelo responsável institucional antes da execução de exclusão/anonimização.

## 5. Backup e restauração

O procedimento implementado/documentado está em [DB-048](../../BancoNexa/48-rotina-backup-restore-pg-dump.md).

Comandos disponíveis na raiz:

```bash
npm run db:backup
npm run db:restore -- backups/ARQUIVO.dump nexa_senai_db
```

O fluxo descrito gera dump, checksum SHA-256 e mantém os sete backups mais recentes. A restauração deve ocorrer primeiro em ambiente isolado, com verificação de integridade antes de substituir qualquer banco ativo.

### Metas de continuidade propostas

| Indicador | Meta inicial proposta | Status |
|---|---|---|
| RPO (perda máxima de dados) | 24 horas, com backup diário | Proposta pendente de aprovação |
| RTO (tempo de recuperação) | 8 horas | Proposta pendente de teste e aprovação |
| Retenção operacional de backups | 7 cópias mais recentes, conforme script | Implementação descrita em DB-048 |
| Teste de restauração | Trimestral e após mudança relevante | Processo recomendado; evidência pendente |

RPO/RTO só devem ser considerados compromissos depois de aprovados pela instituição, medidos em simulação de desastre e suportados pela infraestrutura real.

## 6. Resposta a incidentes

1. Registrar data, hora, sistema afetado e tipo de incidente sem replicar dados pessoais no chamado.
2. Restringir o acesso comprometido e preservar evidências técnicas.
3. Rotacionar segredos e revogar sessões/tokens quando aplicável.
4. Avaliar quais titulares e categorias de dados podem ter sido afetados.
5. Acionar o responsável institucional por privacidade/segurança para avaliar obrigações de comunicação à ANPD e aos titulares.
6. Documentar causa, impacto, medidas corretivas e prevenção de recorrência.

## 7. Diagnósticos e ética pedagógica

Alertas e diagnósticos explicáveis devem apresentar fatores que contribuíram para o sinal, limitações e contexto temporal. Eles são apoio à decisão docente, não diagnóstico clínico, rótulo permanente ou decisão automática sobre o estudante. Deve existir possibilidade de revisão humana e correção de dados de origem.

## 8. Checklist de governança

- [ ] Controlador e operadores formalmente identificados.
- [ ] Bases legais e finalidades documentadas por categoria de dado.
- [ ] Aviso de privacidade e canal para titulares aprovados.
- [ ] Matriz RBAC validada por testes.
- [ ] Chaves criptográficas armazenadas em gerenciador seguro.
- [ ] Logs revisados para evitar exposição de PII e segredos.
- [ ] Prazos de retenção aprovados pela instituição.
- [ ] Backup e restore testados com evidência.
- [ ] RPO/RTO aprovados e medidos.
- [ ] Processo de incidente e comunicação aprovado.

## Referências

- [Lei nº 13.709/2018 — LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [DB-048 — Backup e restore](../../BancoNexa/48-rotina-backup-restore-pg-dump.md)
- [DB-049 — Retenção e anonimização](../../BancoNexa/49-politicas-retencao-anonimizacao-lgpd.md)
- [Requisitos RNF-04 a RNF-11](../academico/requisitos.md)
