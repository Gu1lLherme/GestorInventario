# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/)
e o projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

> O repositório ainda não publica tags Git. A versão `1.0.0` corresponde à
> versão declarada em `apps/app/pubspec.yaml` (`1.0.0+1`) e ao estado atual da
> branch `main`.

## [Não lançado]

Sem alterações registradas neste arquivo até o momento.

## [1.0.0] - 2026-11-10

### Adicionado

- Aplicação Flutter multiplataforma (`apps/app`) para Web, Android, iOS,
  Windows, macOS e Linux, com tema próprio, fontes Inter e Plus Jakarta Sans e
  identidade visual do Gestor de Inventário.
- Portal de acesso `/login` com cards separados para inventariante e família,
  validação local do token de auditoria (mínimo de 16 caracteres) e layout
  responsivo.
- Autenticação `/auth` com cadastro e login via Supabase Auth, política de senha
  forte (oito caracteres, maiúscula, minúscula e caractere especial), mensagens
  de erro traduzidas e sessão reativa às mudanças de autenticação.
- Seleção de inventários em `/inventarios`, com redirecionamento automático para
  o onboarding quando o usuário ainda não possui inventário e tratamento de
  erro com nova tentativa.
- Onboarding em três etapas: dados do espólio, família (inventariante
  obrigatório e inclusão de múltiplos familiares) e bens (mínimo de um bem).
  Os rascunhos permanecem em memória até a conclusão.
- Consulta de CEP via ViaCEP com timeout, tratamento de CEP inexistente e
  fallback para preenchimento manual do endereço.
- Área do inventário em `/inventario/:id/{home,bens,familia,config}`, com
  navegação adaptativa (barra lateral em telas expandidas e navegação inferior
  em telas compactas).
- Dashboard com patrimônio líquido, total de ativos, total de dívidas, saldo em
  caixa, gráficos e movimentações recentes.
- Cadastro, edição, detalhamento e exclusão de bens, com natureza ativo/passivo,
  tipo, valor, identificação, documento e endereço estruturado.
- Lançamentos de caixa (receita/despesa) vinculados ao inventário ou a um bem,
  com categorias, data, valor e comprovante.
- Gestão de familiares/herdeiros com papéis, parentesco, percentual de partilha,
  CPF e telefone.
- Tela de configurações do inventário e encerramento de sessão.
- Acesso de auditoria somente leitura em `/auditoria?token=...`, apoiado pelo
  token do inventário e pela RPC `obter_painel_herdeiro`.
- Experiência freemium com identificação do plano, bloqueios contextuais,
  registro de interesse no plano completo e limites aplicados no cliente e no
  banco: um inventário gratuito, um bem contábil selecionado e até cinco
  transações nesse bem.
- Camada reutilizável de validação e formatação (`input_rules.dart` e
  `formatters.dart`) para CPF, telefone, e-mail, senha, CEP, valores monetários
  e token de auditoria.
- Layout adaptativo com breakpoints para telas compactas (`< 600`), médias
  (`600–1023`) e expandidas (`>= 1024`), incluindo respeito à preferência de
  animações reduzidas.
- PWA com `manifest.json`, ícones, metadados de instalação e otimizações de
  carregamento no Flutter Web.
- Pacote de domínio compartilhado (`packages/domain`) com entidades, enums e
  regras puras reutilizadas pelo aplicativo e pela API.
- API Dart com Shelf (`services/api`) com endpoint `GET /health`, logs de
  requisição e cabeçalhos de segurança.
- Banco Supabase com tabelas de inventários, herdeiros, bens, transações,
  pagamentos, leads, planos de usuário e interesses de upgrade; enums, índices,
  timestamps, view `vw_resumo_inventario`, RPCs de dashboard/auditoria e
  políticas RLS por proprietário.
- Controle de entitlements no banco com criação automática do plano gratuito no
  cadastro, sincronização do status de pagamento e validação transacional dos
  limites freemium.
- Testes automatizados do Flutter para autenticação, portal, CEP, layout,
  responsividade, validação de entradas, lista de inventários, rascunhos de
  onboarding, dashboard/freemium e modelos de domínio; teste de health check da
  API e testes unitários do pacote de domínio.
- Monorepo organizado em `apps/`, `packages/`, `services/`, `supabase/`,
  `scripts/` e `docs/`.
- Documentação da solução em `README.md`, `docs/RefatoraçãoEstrutura.md`,
  `docs/Evolution/JornadaUsuario.md`, `supabase/README.md`,
  `supabase/migrations/README.md`, `services/api/README.md` e
  `apps/marketing/README.md`.
- Landing page estática em `apps/marketing` com proposta de valor, seções de
  produto, formulário de captura de leads e integração preparada com a tabela
  `leads` do Supabase.

### Alterado

- Cliente Flutter migrado de `frontend/` para `apps/app`, com separação em
  `core/` e `features/<feature>/{data,presentation}`.
- Telas monolíticas divididas em arquivos por responsabilidade: portal,
  autenticação, lista de inventários, onboarding, dashboard, bens, família,
  configurações e auditoria.
- Formulários de bem, familiar e transação extraídos para arquivos próprios.
- Entidades e modelos movidos para `packages/domain`, eliminando dependência de
  Flutter nas regras de domínio.
- Fluxo de autenticação passou a reagir ao estado da sessão do Supabase, sem
  necessidade de recarregar a aplicação.
- Navegação e ações de primeiro acesso simplificadas: `/inventarios` é a rota
  canônica, o estado vazio leva ao onboarding e o logout permanece nas
  configurações.
- Dashboard e lista de inventários redesenhados para telas compactas,
  intermediárias e expandidas.
- Build da Vercel passou a usar Flutter 3.47.4 instalado por script, com saída em
  `build/web` e suporte a WebAssembly.
- Cabeçalhos de cache e segurança do Flutter Web ajustados no `vercel.json`.
- Landing e aplicativo passaram a ser publicados como projetos Vercel
  independentes, ambos alimentados pelo mesmo repositório.

### Corrigido

- Sessão de autenticação que não atualizava a interface após login/logout.
- Configuração de Root Directory e comandos de build da Vercel para o projeto
  Flutter.
- Ícones de launcher Android/iOS substituídos pela identidade visual do produto.
- Validação de formulários padronizada, evitando submissões com CPF, telefone,
  CEP, senha ou valores inválidos.
- Layouts com overflow em larguras compactas e médias.
- Seleção de bem contábil no plano gratuito endurecida para impedir acesso a
  bens bloqueados.
- Privilégios de execução das RPCs freemium restringidos aos papéis previstos.

### Segurança

- RLS habilitado nas tabelas do domínio, com isolamento por inventariante.
- Funções de validação e RPCs com `security definer`, `search_path` fixo e
  validação de vínculo do usuário com o inventário.
- Grants explícitos para `authenticated` e `anon` apenas nas RPCs necessárias.
- Segredos, tokens, senhas e chaves `service_role` mantidos fora do Git via
  `.gitignore` e variáveis de ambiente.
- Cabeçalhos `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`,
  COOP e COEP aplicados nos artefatos publicados.

### Histórico de entregas

| Data | Commit | Marco |
| --- | --- | --- |
| 2026-10-18 | `1eec35c` | Commit inicial do repositório |
| 2026-11-02 | `d40bdc6` | Primeira versão do app Flutter com inventário, onboarding e autenticação |
| 2026-11-02 | `2e1a7f3` | Layout adaptativo, dashboard inicial e deploy na Vercel |
| 2026-11-02 | `d6dc5f3` | Correção do Root Directory na Vercel |
| 2026-11-02 | `33c3ae7` | Simplificação dos comandos de build da Vercel |
| 2026-11-02 | `2086291` | Substituição dos ícones padrão pelo branding do produto |
| 2026-11-03 | `d8bc61c` | Fluxo de sessão autenticada reativo |
| 2026-11-05 | `8e00fc0` | Camada reutilizável de validação de entradas |
| 2026-11-05 | `e198c90` | Responsividade, dashboard e gráficos |
| 2026-11-09 | `e7d3703` | Reorganização em monorepo e documentação da solução |
| 2026-11-09 | `fb45585` | Jornada de primeiro acesso, ViaCEP e endereço estruturado |
| 2026-11-10 | `779973f` | Experiência freemium, entitlements e otimização PWA |

## Apêndice A — Disponibilização dos artefatos

| Artefato | Diretório | Tecnologia | Onde é executado | Situação |
| --- | --- | --- | --- | --- |
| Aplicação SaaS | `apps/app` | Flutter 3.47.4 / Dart 3.13.3 | Vercel — <https://gestorinventario-two.vercel.app/> | Publicado; build WebAssembly em `build/web` |
| Landing page | `apps/marketing` | HTML estático | Vercel, projeto separado com Root Directory `apps/marketing` | Pronta para publicação; captura de leads depende das variáveis do Supabase |
| API | `services/api` | Dart + Shelf | Ambiente local (`127.0.0.1:8080`) | Apenas `GET /health`; sem deploy de produção |
| Domínio compartilhado | `packages/domain` | Dart puro | Consumido por `apps/app` e `services/api` | Versionado e testado |
| Banco de dados | `supabase/` | PostgreSQL 17, Auth, Storage, RLS | Supabase hospedado (`insthydbqeelwtgnmxyj`) e ambiente local via CLI | Três migrations versionadas; seed local vazio |
| Versionamento | Raiz | Git + GitHub | <https://github.com/Gu1lLherme/GestorInventario> | `main` estável; branches curtas por entrega; sem tags ou releases |
| Hospedagem | Raiz e `apps/marketing` | Vercel + Supabase | Dois projetos Vercel e um projeto Supabase | App e banco ativos; landing pendente de configuração; API sem host |
| CI/CD | `.github/` | — | — | Não há pipelines de CI/CD; deploy do app é acionado pela integração Git da Vercel |

### Como cada artefato é buildado

- **Flutter Web:** `scripts/vercel-install-flutter.sh` instala o Flutter 3.47.4 e
  executa `pub get`; `scripts/vercel-build-flutter.sh` executa
  `flutter build web --release --wasm` e copia o resultado para `build/web`.
- **Landing:** não possui build; a Vercel publica `apps/marketing` diretamente.
- **API:** execução local com `dart pub get` e `dart run bin/server.dart`; não há
  Dockerfile nem pipeline de container.
- **Banco:** migrations aplicadas manualmente com `npm run db:deploy`; o fluxo
  local usa `npm run supabase:start`, `npm run db:reset`, `npm run db:lint` e
  `npm run db:test`.

## Apêndice B — Fluxo de entrega atual

```text
Desenvolvimento local
  ├─ Flutter: flutter analyze → flutter test → flutter build web
  ├─ Domínio/API: dart analyze → dart test
  └─ Banco: db:reset → db:lint → db:test
            │
            ▼
  Branch curta → merge em main
            │
            ├─ Vercel: publica o app Flutter automaticamente
            ├─ Vercel: publica a landing (projeto separado)
            └─ Supabase: migrations aplicadas manualmente com db:deploy
```

## Apêndice C — Lacunas conhecidas de infraestrutura

- Não existe workflow em `.github/workflows` para executar análise, testes e
  build a cada pull request ou push.
- A API Dart ainda não possui Dockerfile, hospedagem de produção, autenticação,
  OpenAPI/Swagger ou endpoints de negócio.
- O contrato REST da API não está documentado; o guia da solução prevê OpenAPI
  3.1 e Swagger UI em `/docs`.
- As migrations não são aplicadas automaticamente pelo deploy da Vercel; o envio
  ao banco remoto é uma etapa manual e revisada.
- Não há tags Git, releases ou versionamento automatizado do aplicativo.
- A landing mantém placeholders para URL e chave pública do Supabase, sendo
  necessário configurá-las no projeto Vercel para ativar a captura de leads.
- O `seed.sql` local está vazio e ainda não cobre cenários de desenvolvimento.
- Não há testes pgTAP versionados para RLS; o diretório `supabase/tests`
  contém apenas o guia de cenários esperados.
- A publicação da API e a de dados precisam de observabilidade, rate limit e
  trilha de auditoria antes de entrar em produção.
