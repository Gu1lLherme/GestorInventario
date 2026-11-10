-- O projeto concede EXECUTE automaticamente para anon em novas funcoes.
-- Somente a auditoria por token deve permanecer publica.

revoke all on function public.tem_plano_premium() from anon;
revoke all on function public.selecionar_bem_contabil(uuid, uuid) from anon;
revoke all on function public.registrar_interesse_upgrade(text) from anon;
revoke all on function public.obter_dashboard_inventario(uuid) from anon;

grant execute on function public.tem_plano_premium() to authenticated;
grant execute on function public.selecionar_bem_contabil(uuid, uuid) to authenticated;
grant execute on function public.registrar_interesse_upgrade(text) to authenticated;
grant execute on function public.obter_dashboard_inventario(uuid) to authenticated;
grant execute on function public.obter_painel_herdeiro(uuid) to anon, authenticated;
