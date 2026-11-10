-- Impede que a coluna seja alterada diretamente depois do primeiro lancamento.
-- A RPC selecionar_bem_contabil ja aplicava esta regra; o trigger garante a
-- mesma protecao para qualquer cliente da Data API.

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
