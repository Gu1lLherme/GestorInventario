# Supabase local e remoto

Este diretório é a fonte versionada do backend gerenciado:

- `config.toml`: serviços e configurações do ambiente local;
- `migrations/`: schema, funções, views, triggers e políticas RLS;
- `seed.sql`: somente dados fictícios e reproduzíveis;
- `tests/`: testes pgTAP, principalmente autorização e isolamento;
- `templates/`: SQL ainda não promovido a migration.

O projeto hospedado vinculado é `insthydbqeelwtgnmxyj`. O bloco
`remotes.production` de `config.toml` registra as diferenças conhecidas do
ambiente remoto sem substituir as configurações locais.

## Pré-requisitos

- Node.js 20 ou superior;
- Docker Desktop ou outro runtime compatível em execução;
- login da Supabase CLI feito com um Personal Access Token.

Na raiz do repositório:

```powershell
npm install
$tokenSupabase = Read-Host "Cole o Personal Access Token"
npx supabase login --token $tokenSupabase
Remove-Variable tokenSupabase
npx supabase link --project-ref insthydbqeelwtgnmxyj
```

Não salve tokens, senha do banco, `service_role` ou dados reais no Git.

## Sincronização inicial do projeto existente

Este passo acontece uma única vez. Ele captura o schema remoto atual em uma
migration-base e registra essa migration como já aplicada no remoto:

```powershell
npx supabase migration list --remote
npx supabase db pull initial_schema --remote --yes
npx supabase migration list --remote
```

O comando usa um banco-sombra e, por isso, exige Docker. Revise a migration
gerada antes de criar qualquer migration posterior.

## Subir o ambiente local

```powershell
npm run supabase:start
npm run db:reset
npm run supabase:status
```

Serviços padrão:

- API: <http://127.0.0.1:54321>;
- PostgreSQL: `127.0.0.1:54322`;
- Supabase Studio: <http://127.0.0.1:54323>;
- Mailpit: <http://127.0.0.1:54324>.

`db:reset` apaga somente o banco local, reaplica todas as migrations em ordem e
executa `seed.sql`. Ele nunca deve ser apontado para produção.

Para executar o Flutter contra o Supabase local, copie a chave pública exibida
por `npm run supabase:status`:

```powershell
cd apps/app
flutter run -d chrome --web-port=3000 `
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 `
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA_LOCAL
```

Sem esses argumentos, a configuração atual do aplicativo usa o projeto remoto.

## Criar uma alteração de banco

1. Crie uma migration com nome descritivo:

   ```powershell
   npm run db:migration:new -- add_structured_address_to_bens
   ```

2. Edite o SQL criado em `supabase/migrations/<timestamp>_nome.sql`.
3. Recrie o banco local e valide que o histórico é reproduzível:

   ```powershell
   npm run db:reset
   npm run db:lint
   npm run db:test
   ```

4. Execute o aplicativo contra o ambiente local e teste a jornada afetada.

Se uma alteração for feita pelo Studio **local**, transforme a diferença em
migration antes de continuar:

```powershell
npx supabase db diff -f nome_da_alteracao
npm run db:reset
```

Evite alterar tabelas diretamente no Dashboard remoto. Isso cria divergência
entre o Git e o banco hospedado.

## Atualizar o remoto

Depois de revisar e versionar a migration:

```powershell
npm run db:deploy:check
npm run db:deploy
npm run db:migrations
```

`db:deploy:check` mostra as migrations pendentes sem executar SQL. O comando
`db:deploy` aplica somente migrations ainda ausentes no histórico remoto. Seed
local não é enviado por esses scripts.

Para comparar as configurações locais com o projeto hospedado:

```powershell
npm run db:config:diff
```

Arquivos em `supabase/` não alteram nenhum banco automaticamente. A Vercel
publica o Flutter, mas não executa migrations. O envio ao banco remoto é sempre
uma etapa explícita e revisada.

## Parar o ambiente

```powershell
npm run supabase:stop
```

Os volumes locais são preservados. Use `npm run db:reset` quando precisar
reconstruir o banco exclusivamente a partir do Git.
