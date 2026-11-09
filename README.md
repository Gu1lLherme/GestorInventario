# Gestor de Inventário

SaaS para gestão patrimonial, contábil e colaborativa de inventários e
espólios.

[Acessar a aplicação](https://gestorinventario-two.vercel.app/) ·
[Guia da solução](docs/RefatoraçãoEstrutura.md)

## A dor

Durante um inventário, bens, dívidas, documentos e movimentações financeiras
costumam ficar distribuídos entre planilhas, mensagens e diferentes pessoas.
Isso reduz a transparência, dificulta a prestação de contas e aumenta o risco de
conflitos entre inventariante, familiares e profissionais envolvidos.

## Como resolve

O Gestor de Inventário centraliza:

- bens, direitos, dívidas e obrigações;
- receitas, despesas e saldo do espólio;
- indicadores patrimoniais e financeiros;
- participantes e permissões;
- compartilhamento familiar somente leitura;
- futura trilha de auditoria, contabilidade completa e recursos por assinatura.

## Para quem serve

- inventariantes;
- herdeiros e familiares;
- advogados de inventário;
- contadores e administradores patrimoniais.

## Arquitetura

```text
Landing ──▶ Flutter ──▶ Supabase Auth/Postgres/RLS
                │
                └────▶ API Dart ──▶ pagamentos e integrações
```

O Flutter é o cliente multiplataforma. O Supabase protege e armazena os dados.
A API Dart executa operações privilegiadas, como pagamentos, webhooks, convites,
compartilhamentos e processos contábeis transacionais.

## Monorepo

```text
apps/app          Aplicação Flutter
apps/marketing    Landing page
packages/domain   Entidades e regras Dart compartilhadas
services/api      API Dart com Shelf
supabase          Migrations e testes de RLS
scripts           Build do Flutter na Vercel
docs              Guia técnico e funcional
```

## Executar o Flutter

```powershell
cd apps/app
flutter pub get
flutter run `
  --dart-define=SUPABASE_URL=https://seu-projeto.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=sua-chave-publicavel
```

## Banco local com Supabase

O schema do banco é controlado pelas migrations em `supabase/migrations`. Para
subir Postgres, Auth, Storage e Studio localmente:

```powershell
npm install
npm run supabase:start
npm run db:reset
```

O fluxo completo para capturar o schema existente, criar migrations, testar
localmente e atualizar o remoto está em
[`supabase/README.md`](supabase/README.md).

## Executar a API Dart

```powershell
cd services/api
dart pub get
$env:HOST = '127.0.0.1'
$env:PORT = '8080'
dart run bin/server.dart
```

Teste o serviço em <http://localhost:8080/health>.

## Qualidade

```powershell
cd apps/app
flutter analyze
flutter test
flutter build web --release

cd ../../services/api
dart analyze
dart test
```

## Deploy

O mesmo repositório alimenta projetos independentes:

- SaaS Flutter: Vercel com Root Directory `.`;
- Marketing: Vercel com Root Directory `apps/marketing`;
- API Dart: serviço de container separado quando os endpoints de negócio forem
  implementados.

Os scripts em `scripts/` instalam o Flutter e geram `build/web` para o projeto
SaaS na Vercel.

## Documentação

O [Guia da Solução](docs/RefatoraçãoEstrutura.md) detalha arquitetura, execução,
Supabase, API Dart, contabilidade, compartilhamento read-only, paywall,
OpenAPI/Swagger e roadmap.
