# Migrations

As migrations existentes do projeto Supabase serão adicionadas aqui em ordem
cronológica. Cada mudança de schema, RPC, view ou política RLS deve entrar em
uma nova migration revisável.

Antes de adicionar a primeira migration de mudança, execute o `db pull` descrito
em `supabase/README.md` para capturar o schema remoto existente. O SQL de
endereço dos bens está temporariamente em `supabase/templates` justamente para
não ser ordenado antes dessa migration-base.
