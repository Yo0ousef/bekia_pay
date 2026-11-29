select count(*) from public.profiles where points_balance < 0;
select count(*) from public.products where quantity_available < 0;

alter table public.profiles
  add constraint points_balance_non_negative check (points_balance >= 0);

alter table public.products
  add constraint quantity_available_non_negative check (quantity_available >= 0);

revoke execute on function public.create_order(jsonb) from public, anon;
revoke execute on function public.cancel_order_and_delete(uuid) from public, anon;
grant execute on function public.create_order(jsonb) to authenticated;
grant execute on function public.cancel_order_and_delete(uuid) to authenticated;