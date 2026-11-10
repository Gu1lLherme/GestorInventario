-- Entitlements freemium/premium e limites contabeis.
-- A tabela planos_usuario passa a ser a fonte de verdade. O campo
-- inventarios.status_pagamento permanece apenas como espelho temporario.

create table if not exists public.planos_usuario (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plano text not null default 'freemium'
    check (plano in ('freemium', 'premium')),
  status text not null default 'ativo'
    check (status in ('ativo', 'inativo', 'cancelado', 'inadimplente')),
  origem text not null default 'sistema'
    check (origem in ('sistema', 'manual', 'mercado_pago')),
  provedor_cliente_id text,
  provedor_assinatura_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.planos_usuario enable row level security;

create table if not exists public.interesses_upgrade (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  funcionalidade text not null
    check (funcionalidade in (
      'segundo_inventario',
      'contabilidade_outro_bem',
      'mais_transacoes',
      'compartilhamento_familiar'
    )),
  quantidade_solicitacoes integer not null default 1
    check (quantidade_solicitacoes > 0),
  primeira_solicitacao_em timestamptz not null default now(),
  ultima_solicitacao_em timestamptz not null default now(),
  unique (user_id, funcionalidade)
);

alter table public.interesses_upgrade enable row level security;

alter table public.inventarios
  add column if not exists bem_contabil_freemium_id uuid;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'inventarios_bem_contabil_freemium_id_fkey'
      and conrelid = 'public.inventarios'::regclass
  ) then
    alter table public.inventarios
      add constraint inventarios_bem_contabil_freemium_id_fkey
      foreign key (bem_contabil_freemium_id)
      references public.bens(id)
      on delete set null;
  end if;
end
$$;

create index if not exists transacoes_bem_tipo_idx
  on public.transacoes (bem_id, tipo);

create or replace function public.criar_plano_usuario_padrao()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.planos_usuario (user_id)
  values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists criar_plano_usuario_apos_cadastro on auth.users;
create trigger criar_plano_usuario_apos_cadastro
after insert on auth.users
for each row execute function public.criar_plano_usuario_padrao();

insert into public.planos_usuario (user_id)
select id from auth.users
on conflict (user_id) do nothing;

update public.planos_usuario p
set plano = 'premium',
    status = 'ativo',
    origem = 'manual',
    updated_at = now()
from auth.users u
where u.id = p.user_id
  and lower(u.email) = 'guilhermebarreto.aju@gmail.com';

create or replace function public.tem_plano_premium()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.planos_usuario p
    where p.user_id = auth.uid()
      and p.plano = 'premium'
      and p.status = 'ativo'
  );
$$;

create or replace function public.sincronizar_status_pagamento()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.inventarios
  set status_pagamento = (
    new.plano = 'premium' and new.status = 'ativo'
  )
  where inventariante_id = new.user_id;
  return new;
end;
$$;

drop trigger if exists sincronizar_status_pagamento_plano
  on public.planos_usuario;
create trigger sincronizar_status_pagamento_plano
after insert or update of plano, status on public.planos_usuario
for each row execute function public.sincronizar_status_pagamento();

alter table public.inventarios alter column status_pagamento set default false;

update public.inventarios i
set status_pagamento = exists (
  select 1
  from public.planos_usuario p
  where p.user_id = i.inventariante_id
    and p.plano = 'premium'
    and p.status = 'ativo'
);

create or replace function public.validar_inventario_plano()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_premium boolean;
begin
  if tg_op = 'UPDATE'
     and new.inventariante_id is distinct from old.inventariante_id then
    raise exception using
      errcode = '42501',
      message = 'O responsavel pelo inventario nao pode ser alterado.';
  end if;

  select exists (
    select 1 from public.planos_usuario p
    where p.user_id = new.inventariante_id
      and p.plano = 'premium'
      and p.status = 'ativo'
  ) into v_premium;

  new.status_pagamento := v_premium;

  if tg_op = 'INSERT' and not v_premium then
    perform pg_advisory_xact_lock(
      hashtextextended(new.inventariante_id::text, 0)
    );
    if exists (
      select 1 from public.inventarios i
      where i.inventariante_id = new.inventariante_id
        and i.id <> new.id
    ) then
      raise exception using
        errcode = 'P0001',
        message = 'FREE_INVENTORY_LIMIT';
    end if;
  end if;

  if new.bem_contabil_freemium_id is not null
     and not exists (
       select 1 from public.bens b
       where b.id = new.bem_contabil_freemium_id
         and b.inventario_id = new.id
     ) then
    raise exception using
      errcode = '23514',
      message = 'O bem contábil deve pertencer ao inventário.';
  end if;

  if tg_op = 'UPDATE'
     and not v_premium
     and new.bem_contabil_freemium_id is distinct from old.bem_contabil_freemium_id
     and old.bem_contabil_freemium_id is not null
     and exists (
       select 1 from public.transacoes t
       where t.inventario_id = old.id
         and t.bem_id = old.bem_contabil_freemium_id
     ) then
    raise exception using
      errcode = 'P0001',
      message = 'FREE_ASSET_LOCKED';
  end if;

  return new;
end;
$$;

drop trigger if exists validar_inventario_plano_trigger
  on public.inventarios;
create trigger validar_inventario_plano_trigger
before insert or update on public.inventarios
for each row execute function public.validar_inventario_plano();

-- Para os dados atuais: seleciona automaticamente quando existe um unico bem.
with unicos as (
  select inventario_id, min(id::text)::uuid as bem_id
  from public.bens
  group by inventario_id
  having count(*) = 1
)
update public.inventarios i
set bem_contabil_freemium_id = u.bem_id
from unicos u
where u.inventario_id = i.id
  and not i.status_pagamento
  and i.bem_contabil_freemium_id is null;

create or replace function public.selecionar_bem_contabil(
  p_inventario_id uuid,
  p_bem_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inventario public.inventarios%rowtype;
begin
  if auth.uid() is null then
    raise exception using errcode = '42501', message = 'Sessao expirada.';
  end if;

  select * into v_inventario
  from public.inventarios
  where id = p_inventario_id
    and inventariante_id = auth.uid()
  for update;

  if not found then
    raise exception using errcode = '42501', message = 'Inventario nao encontrado.';
  end if;

  if not exists (
    select 1 from public.bens b
    where b.id = p_bem_id and b.inventario_id = p_inventario_id
  ) then
    raise exception using errcode = '23514', message = 'Bem invalido para este inventario.';
  end if;

  if not public.tem_plano_premium()
     and v_inventario.bem_contabil_freemium_id is distinct from p_bem_id
     and v_inventario.bem_contabil_freemium_id is not null
     and exists (
       select 1 from public.transacoes t
       where t.inventario_id = p_inventario_id
         and t.bem_id = v_inventario.bem_contabil_freemium_id
     ) then
    raise exception using errcode = 'P0001', message = 'FREE_ASSET_LOCKED';
  end if;

  update public.inventarios
  set bem_contabil_freemium_id = p_bem_id,
      updated_at = now()
  where id = p_inventario_id;

  return p_bem_id;
end;
$$;

create or replace function public.validar_transacao_plano()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inventario public.inventarios%rowtype;
  v_quantidade integer;
begin
  select * into v_inventario
  from public.inventarios
  where id = new.inventario_id
    and inventariante_id = auth.uid()
  for update;

  if not found then
    raise exception using errcode = '42501', message = 'Inventario nao encontrado.';
  end if;

  if new.bem_id is null or not exists (
    select 1 from public.bens b
    where b.id = new.bem_id and b.inventario_id = new.inventario_id
  ) then
    raise exception using errcode = '23514', message = 'Selecione um bem valido para o lancamento.';
  end if;

  if public.tem_plano_premium() then
    return new;
  end if;

  if v_inventario.bem_contabil_freemium_id is null
     or new.bem_id <> v_inventario.bem_contabil_freemium_id then
    raise exception using errcode = 'P0001', message = 'FREE_ASSET_REQUIRED';
  end if;

  select count(*) into v_quantidade
  from public.transacoes t
  where t.inventario_id = new.inventario_id
    and t.bem_id = new.bem_id
    and t.tipo = new.tipo
    and (tg_op = 'INSERT' or t.id <> new.id);

  if v_quantidade >= 5 then
    raise exception using errcode = 'P0001', message = 'FREE_TRANSACTION_LIMIT';
  end if;

  return new;
end;
$$;

drop trigger if exists validar_transacao_plano_trigger
  on public.transacoes;
create trigger validar_transacao_plano_trigger
before insert or update on public.transacoes
for each row execute function public.validar_transacao_plano();

create or replace function public.registrar_interesse_upgrade(
  p_funcionalidade text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception using errcode = '42501', message = 'Sessao expirada.';
  end if;
  if p_funcionalidade not in (
    'segundo_inventario',
    'contabilidade_outro_bem',
    'mais_transacoes',
    'compartilhamento_familiar'
  ) then
    raise exception using errcode = '22023', message = 'Funcionalidade invalida.';
  end if;

  insert into public.interesses_upgrade (user_id, funcionalidade)
  values (auth.uid(), p_funcionalidade)
  on conflict (user_id, funcionalidade) do update
  set quantidade_solicitacoes = public.interesses_upgrade.quantidade_solicitacoes + 1,
      ultima_solicitacao_em = now();
end;
$$;

create or replace function public.obter_dashboard_inventario(
  p_inventario_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inventario public.inventarios%rowtype;
  v_resumo record;
  v_premium boolean;
begin
  select * into v_inventario
  from public.inventarios
  where id = p_inventario_id and inventariante_id = auth.uid();
  if not found then
    raise exception using errcode = '42501', message = 'Inventario nao encontrado.';
  end if;

  select * into v_resumo
  from public.vw_resumo_inventario
  where inventario_id = p_inventario_id;
  v_premium := public.tem_plano_premium();

  return jsonb_build_object(
    'resumo', to_jsonb(v_resumo),
    'bens', coalesce((
      select jsonb_agg(to_jsonb(b) order by b.descricao)
      from public.bens b where b.inventario_id = p_inventario_id
    ), '[]'::jsonb),
    'transacoes', coalesce((
      select jsonb_agg(to_jsonb(t) order by t.data_transacao desc, t.created_at desc)
      from public.transacoes t where t.inventario_id = p_inventario_id
    ), '[]'::jsonb),
    'acesso', jsonb_build_object(
      'premium', v_premium,
      'bem_contabil_freemium_id', v_inventario.bem_contabil_freemium_id,
      'entradas_usadas', (
        select count(*) from public.transacoes t
        where t.inventario_id = p_inventario_id
          and t.bem_id = v_inventario.bem_contabil_freemium_id
          and t.tipo = 'receita'
      ),
      'saidas_usadas', (
        select count(*) from public.transacoes t
        where t.inventario_id = p_inventario_id
          and t.bem_id = v_inventario.bem_contabil_freemium_id
          and t.tipo = 'despesa'
      ),
      'limite_por_tipo', 5
    )
  );
end;
$$;

create or replace function public.obter_painel_herdeiro(p_token uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inventario record;
begin
  select r.* into v_inventario
  from public.vw_resumo_inventario r
  join public.planos_usuario p on p.user_id = r.inventariante_id
  where r.token_auditoria = p_token
    and p.plano = 'premium'
    and p.status = 'ativo';

  if not found then
    raise exception 'Token invalido ou compartilhamento nao liberado.';
  end if;

  return jsonb_build_object(
    'resumo', to_jsonb(v_inventario),
    'herdeiros', coalesce((select jsonb_agg(h) from public.herdeiros h where h.inventario_id = v_inventario.inventario_id), '[]'::jsonb),
    'bens', coalesce((select jsonb_agg(b) from public.bens b where b.inventario_id = v_inventario.inventario_id), '[]'::jsonb),
    'transacoes', coalesce((select jsonb_agg(t order by t.data_transacao desc) from public.transacoes t where t.inventario_id = v_inventario.inventario_id), '[]'::jsonb)
  );
end;
$$;

drop policy if exists "Usuario visualiza o proprio plano" on public.planos_usuario;
create policy "Usuario visualiza o proprio plano"
on public.planos_usuario for select to authenticated
using (user_id = auth.uid());

drop policy if exists "Usuario visualiza os proprios interesses" on public.interesses_upgrade;
create policy "Usuario visualiza os proprios interesses"
on public.interesses_upgrade for select to authenticated
using (user_id = auth.uid());

drop policy if exists "Inventariante gerencia próprio inventário" on public.inventarios;
drop policy if exists "Inventariante visualiza o próprio inventário" on public.inventarios;
drop policy if exists "Inventariante cria o próprio inventário" on public.inventarios;
drop policy if exists "Inventariante atualiza o próprio inventário" on public.inventarios;
drop policy if exists "Inventariante exclui o próprio inventário" on public.inventarios;

create policy "Inventariante visualiza o próprio inventário"
on public.inventarios for select to authenticated
using (inventariante_id = auth.uid());
create policy "Inventariante cria o próprio inventário"
on public.inventarios for insert to authenticated
with check (inventariante_id = auth.uid());
create policy "Inventariante atualiza o próprio inventário"
on public.inventarios for update to authenticated
using (inventariante_id = auth.uid())
with check (inventariante_id = auth.uid());
create policy "Inventariante exclui o próprio inventário"
on public.inventarios for delete to authenticated
using (inventariante_id = auth.uid());

drop policy if exists "Inventariante edita/exclui transações se Paywall pago" on public.transacoes;
drop policy if exists "Inventariante insere transações apenas se Paywall pago" on public.transacoes;
drop policy if exists "Inventariante visualiza transações" on public.transacoes;
drop policy if exists "Inventariante insere transações permitidas" on public.transacoes;
drop policy if exists "Inventariante atualiza transações permitidas" on public.transacoes;
drop policy if exists "Inventariante exclui transações permitidas" on public.transacoes;

create policy "Inventariante visualiza transações"
on public.transacoes for select to authenticated
using (exists (
  select 1 from public.inventarios i
  where i.id = transacoes.inventario_id and i.inventariante_id = auth.uid()
));
create policy "Inventariante insere transações permitidas"
on public.transacoes for insert to authenticated
with check (exists (
  select 1 from public.inventarios i
  where i.id = transacoes.inventario_id and i.inventariante_id = auth.uid()
));
create policy "Inventariante atualiza transações permitidas"
on public.transacoes for update to authenticated
using (exists (
  select 1 from public.inventarios i
  where i.id = transacoes.inventario_id and i.inventariante_id = auth.uid()
))
with check (exists (
  select 1 from public.inventarios i
  where i.id = transacoes.inventario_id and i.inventariante_id = auth.uid()
));
create policy "Inventariante exclui transações permitidas"
on public.transacoes for delete to authenticated
using (exists (
  select 1 from public.inventarios i
  where i.id = transacoes.inventario_id and i.inventariante_id = auth.uid()
));

revoke all on public.planos_usuario from anon, authenticated;
grant select on public.planos_usuario to authenticated;
revoke all on public.interesses_upgrade from anon, authenticated;
grant select on public.interesses_upgrade to authenticated;

revoke all on function public.tem_plano_premium() from public;
revoke all on function public.selecionar_bem_contabil(uuid, uuid) from public;
revoke all on function public.registrar_interesse_upgrade(text) from public;
revoke all on function public.obter_dashboard_inventario(uuid) from public;
revoke all on function public.obter_painel_herdeiro(uuid) from public;
revoke all on function public.tem_plano_premium() from anon;
revoke all on function public.selecionar_bem_contabil(uuid, uuid) from anon;
revoke all on function public.registrar_interesse_upgrade(text) from anon;
revoke all on function public.obter_dashboard_inventario(uuid) from anon;

grant execute on function public.tem_plano_premium() to authenticated;
grant execute on function public.selecionar_bem_contabil(uuid, uuid) to authenticated;
grant execute on function public.registrar_interesse_upgrade(text) to authenticated;
grant execute on function public.obter_dashboard_inventario(uuid) to authenticated;
grant execute on function public.obter_painel_herdeiro(uuid) to anon, authenticated;
