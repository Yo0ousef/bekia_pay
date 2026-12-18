-- Access rules, part 1 of 2: the private helper functions.
-- Generated from the deployed staging project on 2026-12-18.
-- Apply before part 2: the policies reference these functions.

create schema if not exists private;

CREATE OR REPLACE FUNCTION private.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = auth.uid()
      AND role = 'admin'
  );
$function$;

CREATE OR REPLACE FUNCTION private.set_user_subscription_active_period()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_period_days integer;
  v_reset_period boolean := false;
begin
  if new.status = 'active' then
    if tg_op = 'INSERT' then
      v_reset_period := true;
    else
      v_reset_period := old.status is distinct from 'active'
        or old.plan_id is distinct from new.plan_id;
    end if;

    if v_reset_period then
      select p.period_days
        into v_period_days
      from public.subscription_plans as p
      where p.id = new.plan_id;

      if not found or v_period_days is null or v_period_days <= 0 then
        raise exception 'Subscription plan has no valid period_days'
          using errcode = '22023';
      end if;

      new.started_at := pg_catalog.now();
      new.expires_at := new.started_at + pg_catalog.make_interval(days => v_period_days);
    end if;
  elsif new.status = 'pending' then
    new.expires_at := null;
  end if;

  return new;
end;
$function$;
