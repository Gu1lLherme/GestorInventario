alter table public.bens
  add column if not exists cep text,
  add column if not exists logradouro text,
  add column if not exists numero text,
  add column if not exists complemento text,
  add column if not exists bairro text,
  add column if not exists cidade text,
  add column if not exists uf text;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.bens'::regclass
      and conname = 'bens_cep_formato_check'
  ) then
    alter table public.bens
      add constraint bens_cep_formato_check
      check (cep is null or cep ~ '^[0-9]{8}$');
  end if;

  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.bens'::regclass
      and conname = 'bens_uf_formato_check'
  ) then
    alter table public.bens
      add constraint bens_uf_formato_check
      check (uf is null or uf ~ '^[A-Z]{2}$');
  end if;
end
$$;

comment on column public.bens.cep is
  'CEP brasileiro com oito dígitos, incluindo zeros à esquerda.';
comment on column public.bens.logradouro is 'Logradouro do bem.';
comment on column public.bens.numero is 'Número ou identificação do imóvel.';
comment on column public.bens.complemento is 'Complemento opcional do endereço.';
comment on column public.bens.bairro is 'Bairro do bem.';
comment on column public.bens.cidade is 'Cidade do bem.';
comment on column public.bens.uf is 'Unidade federativa em duas letras maiúsculas.';
