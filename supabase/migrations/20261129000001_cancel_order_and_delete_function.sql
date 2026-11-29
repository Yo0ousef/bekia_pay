CREATE OR REPLACE FUNCTION public.cancel_order_and_delete(p_order_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_points integer;
  v_status text;
  v_rows integer;
begin
  if v_user_id is null then
    raise exception 'Not authenticated';
  end if;

  -- Cancellation is blocked on or after the 25th of each month in Africa/Cairo.
  if extract(day from (now() at time zone 'Africa/Cairo')) >= 25 then
    raise exception 'Orders cannot be canceled on or after the 25th';
  end if;

  select o.total_points, o.status
    into v_points, v_status
  from public.orders as o
  where o.id = p_order_id
    and o.user_id = v_user_id
  for update;

  if not found then
    raise exception 'Order not found';
  end if;

  if v_points is null or v_points < 0 then
    raise exception 'Order has an invalid points total';
  end if;

  if v_status is null or v_status not in ('pending', 'confirmed') then
    raise exception 'Order cannot be canceled in status: %', v_status;
  end if;

  -- Reject malformed historical rows rather than applying unsafe inventory changes.
  if exists (
    select 1
    from public.order_items as oi
    where oi.order_id = p_order_id
      and (oi.product_id is null or oi.quantity <= 0)
  ) then
    raise exception 'Order contains invalid items; cancellation requires review';
  end if;

  if exists (
    select 1
    from public.order_items as oi
    join public.products as p on p.id = oi.product_id
    where oi.order_id = p_order_id
      and p.quantity_available is null
  ) then
    raise exception 'A product has an invalid inventory quantity';
  end if;

  with item_totals as (
    select oi.product_id, sum(oi.quantity)::integer as quantity
    from public.order_items as oi
    where oi.order_id = p_order_id
    group by oi.product_id
  )
  update public.products as p
  set quantity_available = p.quantity_available + item_totals.quantity
  from item_totals
  where p.id = item_totals.product_id;

  update public.profiles as profile
  set points_balance = profile.points_balance + v_points
  where profile.id = v_user_id
    and profile.points_balance is not null;

  get diagnostics v_rows = row_count;
  if v_rows = 0 then
    raise exception 'User profile not found or points balance is invalid';
  end if;

  -- Delete child rows explicitly; this does not rely on FK cascade behavior.
  delete from public.order_items as oi
  where oi.order_id = p_order_id;

  delete from public.orders as o
  where o.id = p_order_id
    and o.user_id = v_user_id;
end;
$function$
