# Guia da Solução — Gestor de Inventário

Este documento é a referência técnica e funcional do Gestor de Inventário. Ele
explica o problema atendido, a arquitetura, os limites entre Flutter, API Dart e
Supabase, o ambiente de desenvolvimento e a estratégia de evolução do SaaS.

## Acesso

- Aplicação: <https://gestorinventario-two.vercel.app/>
- Repositório: <https://github.com/Gu1lLherme/GestorInventario>
- Health check local da API: <http://localhost:8080/health>

## Problema do produto

A administração de um espólio costuma distribuir informações entre planilhas,
documentos, mensagens e diferentes participantes. Isso dificulta saber:

- quais bens e obrigações compõem o patrimônio;
- quanto entrou e saiu do caixa;
- quem alterou ou consultou uma informação;
- quais dados podem ser apresentados aos familiares;
- qual é o valor patrimonial consolidado;
- se o inventariante está prestando contas de forma transparente.

O resultado é retrabalho, insegurança e conflito entre inventariante, herdeiros,
advogados e profissionais contábeis.

## Para quem serve

- inventariantes responsáveis por administrar o espólio;
- herdeiros que precisam acompanhar o patrimônio;
- advogados que conduzem inventários judiciais ou extrajudiciais;
- contadores responsáveis por receitas, despesas e prestação de contas;
- famílias que precisam de uma visão única e auditável dos bens.

## Como a solução resolve

O Gestor de Inventário reúne em um único ambiente:

- cadastro de inventários;
- bens, direitos, dívidas e obrigações;
- receitas e despesas vinculadas ao espólio ou a um bem;
- visão consolidada do patrimônio e do caixa;
- participantes com papéis e permissões;
- compartilhamento somente leitura;
- histórico e futura trilha de auditoria;
- recursos premium liberados por assinatura.

## Jornada do usuário

```text
Dor
  ↓
Pesquisa no Google
  ↓
Landing page
  ↓
Cadastro no SaaS
  ↓
Primeiro inventário + primeiro bem
  ↓
Dashboard apresenta o patrimônio consolidado
  ↓
Prévia de compartilhamento e prestação de contas
  ↓
Aha! moment
  ↓
Paywall contextual
  ↓
Pagamento e liberação de recursos premium
```

A hipótese inicial de ativação é: o usuário cria um inventário, cadastra o
primeiro bem e visualiza o valor consolidado. O pagamento deve ser solicitado
depois que esse valor for percebido, não antes.

Eventos de produto previstos:

- `landing_cta_clicked`;
- `signup_completed`;
- `inventory_created`;
- `first_asset_added`;
- `first_transaction_added`;
- `sharing_previewed`;
- `checkout_started`;
- `subscription_activated`.

## Stack

- **Dart:** linguagem compartilhada pelo cliente, domínio e API.
- **Flutter:** Web, Android, iOS e desktop.
- **Shelf:** servidor HTTP e middlewares da API Dart.
- **Supabase Auth:** identidade e sessão.
- **Supabase PostgreSQL:** persistência, views e funções RPC.
- **Supabase RLS:** autorização no nível do banco.
- **Vercel:** landing page e Flutter Web.
- **Git/GitHub:** versionamento e integração com os deploys.

SQL continua necessário para schema, índices, views, funções e políticas RLS.
Ele faz parte da infraestrutura do Supabase, mesmo com a lógica de aplicação em
Dart.

## Arquitetura

```text
                         ┌──────────────────────┐
 Google / campanhas ───▶ │ apps/marketing       │
                         │ Landing + SEO         │
                         └──────────┬───────────┘
                                    │ cadastro
                                    ▼
┌──────────────────────┐   JWT   ┌────────────────────────┐
│ apps/app             │────────▶│ Supabase               │
│ Flutter              │         │ Auth + Postgres + RLS  │
│ UX e apresentação    │◀────────│ Storage + RPCs         │
└──────────┬───────────┘         └────────────┬───────────┘
           │ operação privilegiada            │ service role
           ▼                                  │ somente servidor
┌──────────────────────┐                      │
│ services/api         │──────────────────────┘
│ Dart + Shelf         │
│ pagamentos, convites │────▶ Provedor de pagamento
│ e integrações        │────▶ E-mail / serviços externos
└──────────────────────┘
```

### Regra principal de confiança

O Flutter nunca é a autoridade final para autorizar um recurso. Ele pode
ocultar ou desabilitar um botão por experiência de uso, mas a autorização deve
ser confirmada por RLS, RPC ou API Dart.

## Estrutura do repositório

```text
GestorInventario/
├── apps/
│   ├── app/                         # cliente Flutter
│   └── marketing/                   # landing pública
├── packages/
│   └── domain/                      # entidades e regras Dart puras
├── services/
│   └── api/                         # backend HTTP Dart/Shelf
├── supabase/
│   ├── migrations/                  # schema, views, RPCs e RLS
│   └── tests/                       # segurança e isolamento
├── scripts/                         # build do Flutter na Vercel
├── docs/                            # documentação versionada
├── vercel.json                      # deploy do Flutter Web
└── README.md
```

## Responsabilidade de cada componente

### Landing — `apps/marketing`

- conteúdo comercial e SEO;
- explicação da dor e da proposta de valor;
- captura de leads;
- redirecionamento para cadastro e login;
- UTMs e métricas de aquisição.

A landing não recebe `service_role`, segredo de pagamento ou acesso direto a
operações administrativas.

### Flutter — `apps/app`

- interface responsiva;
- navegação e estado de apresentação;
- validação imediata de formulários;
- persistência da sessão do Supabase;
- leitura e escrita permitidas pelas políticas RLS;
- apresentação do paywall e dos estados da assinatura.

### Domínio — `packages/domain`

- entidades Dart sem dependência de Flutter;
- value objects e validações de negócio reutilizáveis;
- comandos e resultados compartilhados entre app e API;
- testes unitários das regras puras.

### API Dart — `services/api`

- validar JWT e identidade do usuário;
- criar checkout e portal do cliente;
- receber e verificar assinatura de webhooks;
- atualizar assinatura e entitlements;
- criar, rotacionar e revogar compartilhamentos;
- processar convites entre usuários;
- executar operações contábeis transacionais;
- integrar e-mail, pagamentos e serviços externos;
- acessar `service_role` somente quando indispensável;
- registrar auditoria, idempotência e rate limit.

### Supabase — `supabase`

- autenticação;
- tabelas e relacionamentos;
- RLS;
- views e agregações;
- funções RPC próximas dos dados;
- storage de documentos;
- migrations e testes do banco.

## O que fica na API e o que fica no Supabase

Nem toda consulta precisa passar pela API Dart. Isso acrescentaria latência e
duplicaria a segurança já oferecida pelo RLS.

| Operação | Local recomendado |
| --- | --- |
| Login e renovação de sessão | Supabase Auth pelo Flutter |
| Listar bens permitidos ao usuário | Supabase direto com RLS |
| Consultar dashboard e views | Supabase direto com RLS/RPC |
| CRUD simples autorizado | Supabase com RLS |
| Lançamento contábil com várias alterações atômicas | RPC ou API Dart |
| Fechamento contábil | API Dart + transação no banco |
| Gerar ou revogar link somente leitura | API Dart |
| Consumir visão somente leitura | endpoint restrito/RPC com projeção mínima |
| Criar checkout | API Dart |
| Processar webhook de pagamento | API Dart |
| Confirmar entitlement | RLS/RPC e API Dart |
| Exportar relatório pesado | API Dart ou worker |

## Contabilidade

A parte contábil não deve ser apenas uma coleção de telas. Ela precisa de regras
atômicas e auditáveis.

Operações simples podem continuar no Supabase sob RLS. Operações como fechamento,
estorno, conciliação, geração de demonstrativo e alterações que afetam várias
tabelas devem entrar por uma função RPC transacional ou pela API Dart.

Estrutura prevista:

```text
accounting_entries
accounting_entry_items
accounting_periods
accounting_categories
attachments
audit_events
```

Regras importantes:

- lançamentos não devem ser apagados após fechamento; devem ser estornados;
- valores monetários devem usar tipo decimal no banco;
- toda mutação relevante deve registrar autor, data e origem;
- comandos repetidos devem usar chave de idempotência;
- relatórios devem ser derivados dos lançamentos, e não armazenar totais
  inconsistentes.

## Compartilhamento somente leitura

O compartilhamento deve expor uma projeção mínima dos dados, nunca acesso livre
às tabelas internas.

Fluxo recomendado:

1. Usuário autenticado solicita um link pela API Dart.
2. API verifica membership, plano e entitlement.
3. API cria um token aleatório armazenando somente seu hash.
4. Link recebe validade, escopo e possibilidade de revogação.
5. Consulta pública retorna apenas a view de auditoria autorizada.
6. Tentativas são submetidas a rate limit e registradas.

O token não substitui membership para colaboração. Usuários que editam dados
devem possuir conta e papel em `inventory_members`.

## Paywall, assinatura e entitlements

Tabelas previstas:

```text
accounts
inventory_members
plans
plan_entitlements
subscriptions
invites
webhook_events
```

Fluxo:

1. Flutter solicita checkout à API.
2. API valida usuário e conta.
3. API cria a sessão no provedor de pagamentos.
4. Provedor envia webhook assinado.
5. API verifica assinatura e idempotência.
6. API atualiza `subscriptions` no Supabase.
7. RLS/RPC e API passam a autorizar os recursos do plano.

O Flutter nunca deve confiar apenas em `isPaid`. A fonte de verdade é a
assinatura persistida e o entitlement calculado no servidor.

## Organização interna do Flutter

```text
features/<feature>/
├── data/
│   ├── datasources/
│   ├── dto/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── use_cases/
└── presentation/
    ├── controllers/
    ├── forms/
    ├── screens/
    └── widgets/
```

`core/` contém apenas recursos transversais, como tema, roteamento, configuração,
formatação e widgets reutilizados por várias features.

Refatoração já aplicada:

- `main.dart` contém apenas o bootstrap;
- `inventory_screens.dart` foi dividido em sete telas;
- os formulários de bem, familiar e transação foram separados;
- autenticação e portal possuem arquivos próprios;
- entidades foram movidas para `packages/domain`;
- acesso Supabase do inventário está na camada `data`.

Próximos desacoplamentos:

1. criar `AuthRepository` independente;
2. definir contratos abstratos de repositório no domínio;
3. extrair estado dos widgets para controllers/view models;
4. substituir comandos `Map<String, dynamic>` por objetos tipados;
5. criar testes de contrato entre DTOs Dart e schema Supabase.

## Organização interna da API Dart

À medida que surgirem endpoints, utilizar:

```text
services/api/lib/src/
├── config/                 # ambiente e composição
├── middleware/             # JWT, erros, logs, CORS e rate limit
├── modules/
│   ├── accounting/
│   ├── billing/
│   ├── sharing/
│   └── invitations/
│       ├── controller.dart
│       ├── service.dart
│       ├── repository.dart
│       └── dto.dart
├── shared/
└── app.dart
```

- controller converte HTTP em comando;
- service executa o caso de uso;
- repository conversa com Supabase ou serviço externo;
- middleware resolve preocupações transversais;
- entidades e regras puras ficam em `packages/domain`.

## Como desenvolver e executar a API

Pré-requisitos:

- Dart SDK compatível com o `pubspec.yaml`;
- variáveis de ambiente do ambiente desejado;
- Supabase local ou remoto;
- provedor de pagamento em sandbox quando billing for implementado.

Execução no PowerShell:

```powershell
cd services/api
dart pub get
$env:HOST = '127.0.0.1'
$env:PORT = '8080'
dart run bin/server.dart
```

Verificação:

```powershell
Invoke-RestMethod http://localhost:8080/health
```

Qualidade:

```powershell
dart format .
dart analyze
dart test
```

Quando a integração for implementada, as variáveis da API incluirão, no
mínimo:

```text
SUPABASE_URL
SUPABASE_PUBLISHABLE_KEY
SUPABASE_SERVICE_ROLE_KEY
PAYMENT_SECRET_KEY
PAYMENT_WEBHOOK_SECRET
```

`SUPABASE_SERVICE_ROLE_KEY`, `PAYMENT_SECRET_KEY` e
`PAYMENT_WEBHOOK_SECRET` existem somente no servidor e no cofre do provedor de
deploy. Nunca devem entrar no Git, Flutter ou landing.

## Documentação da API: OpenAPI e Swagger

Swagger funciona com Dart porque ele não depende da linguagem. O contrato deve
ser descrito em **OpenAPI 3.1**, preferencialmente em
`services/api/openapi.yaml`.

Recomendação para esta API Shelf:

1. começar com abordagem **spec-first** e versionar `openapi.yaml`;
2. renderizar o contrato com **Swagger UI** em `/docs`;
3. disponibilizar o arquivo em `/openapi.yaml`;
4. validar o contrato antes do deploy;
5. gerar clientes Dart somente quando o contrato estiver estável.

O pacote `shelf_open_api` pode gerar especificações a partir de anotações, mas
a cobertura de segurança e respostas de erro ainda é parcial. Para billing e
compartilhamento, manter o contrato explícito é mais seguro. O pacote
`openapi_spec` pode ser avaliado para ler, validar e gerar artefatos Dart sem
acoplar o desenho da API às rotas.

Swagger UI é a interface de documentação; OpenAPI é o contrato. Alterações de
endpoint devem atualizar código, testes e contrato na mesma entrega.

## Deploy

### Projetos web na Vercel

O mesmo repositório Git deve alimentar projetos diferentes:

| Projeto | Root Directory | Função |
| --- | --- | --- |
| Gestor Inventário App | `.` | Flutter Web via scripts da raiz |
| Gestor Inventário Marketing | `apps/marketing` | landing estática |

Não é necessário criar outro repositório. Projetos de deploy separados oferecem
domínios, variáveis e ciclos de publicação independentes sem fragmentar o código.

### API Dart

A Vercel não possui runtime Dart nativo. Ela oferece Container Runtime OCI, que
permite executar Dart por Docker, mas essa opção ainda está em beta. Para a API
financeira, a recomendação inicial é:

- manter a API neste monorepo;
- empacotar com Docker;
- usar um serviço de containers estável, como Google Cloud Run;
- avaliar Vercel Container quando os requisitos e limites estiverem validados.

Se for usada a Vercel, crie um terceiro **Vercel Project** conectado ao mesmo
Git, com configuração e variáveis próprias. Não misture segredos da API com os
projetos da landing ou Flutter.

## Supabase e migrations

Antes da primeira alteração de banco:

1. instalar a CLI do Supabase;
2. conectar ao projeto remoto;
3. capturar o schema existente;
4. revisar a migration inicial;
5. adicionar testes de RLS;
6. realizar mudanças futuras exclusivamente por migrations.

Os testes mínimos devem cobrir:

- proprietário;
- administrador;
- contador;
- herdeiro;
- auditor somente leitura;
- usuário autenticado sem vínculo;
- usuário anônimo com token inválido, expirado e revogado;
- assinatura ativa, vencida e cancelada.

## VS Code: pastas uma abaixo da outra

O VS Code compacta diretórios que possuem apenas um filho, exibindo algo como
`assets \ branding`. Para mostrar cada pasta em uma linha:

1. abra Settings com `Ctrl+,`;
2. pesquise por `Compact Folders`;
3. desmarque **Explorer: Compact Folders**.

Ou altere o `settings.json` do usuário:

```json
{
  "explorer.compactFolders": false
}
```

Essa configuração é pessoal e não deve recriar `.vscode` no repositório.

## Fluxo Git

- `main` representa o estado integrável e implantável;
- features devem ser desenvolvidas em branches curtas;
- mudanças de banco acompanham migration e teste de RLS;
- nenhuma credencial deve ser versionada;
- o merge em `main` dispara os projetos configurados na Vercel.

## Critérios de qualidade

- `flutter analyze` sem erros;
- `flutter test` aprovado;
- `flutter build web --release` aprovado;
- build Android aprovado quando houver mudança nativa;
- `dart analyze` e `dart test` na API e packages;
- migrations reproduzíveis;
- RLS testado por papel e entitlement;
- OpenAPI atualizado junto dos endpoints;
- segredos presentes apenas no ambiente do servidor;
- landing, app e API implantados de maneira independente.

## Roadmap técnico

### Fundação

- capturar schema e RLS atuais;
- criar autenticação da API;
- adicionar tratamento de erros e observabilidade;
- publicar OpenAPI e Swagger UI.

### Aquisição e ativação

- preparar landing para produção;
- endpoint real de leads;
- UTMs e analytics;
- medir o Aha! moment.

### Monetização

- planos, subscriptions e entitlements;
- checkout e webhook;
- paywall contextual;
- idempotência e testes de falha.

### Colaboração e contabilidade

- memberships, papéis e convites;
- compartilhamento revogável;
- fechamento e estorno contábil;
- auditoria, exportação e documentos.
