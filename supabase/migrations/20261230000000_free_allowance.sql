-- =============================================================================
-- Day 21: the free allowance, and "basic is zero paid plans"
-- =============================================================================
-- Decision (30 Dec 01:47): a customer holds at most one paid subscription.
-- Basic is not a row, it is what you have when there is no active paid row.
-- Basic carries one pickup per week, counted as a rolling seven days from the
-- customer's last pickup rather than a calendar week.
--
-- What that deletes: no signup trigger, no upgrade swap, no restore-on-expiry,
-- no guard rewrite. The one-current guard stays exactly as it is.
--
-- Three changes:
--   1. app_settings: the allowance numbers, so changing them is a row update
--   2. pickups.subscription_id becomes nullable, because a free pickup has no
--      subscription behind it
--   3. request_pickup gains one branch: paid subscriber uses the plan as today,
--      everyone else uses the free allowance
--
-- Commit as supabase/migrations/20261230000000_free_allowance.sql
-- Safe to run twice.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. The allowance as data
-- -----------------------------------------------------------------------------
create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default pg_catalog.now()
);

alter table public.app_settings enable row level security;

-- No policies at all: nothing but a definer function and the dashboard reads
-- this table. Clients cannot see it, let alone change it.
revoke all on table public.app_settings from public, anon, authenticated;
grant all on table public.app_settings to service_role;

insert into public.app_settings (key, value)
values
  ('free_pickups_per_window', '1'::jsonb),
  ('free_window_days', '7'::jsonb)
on conflict (key) do nothing;

create or replace function private.setting_int(p_key text, p_default integer)
returns integer
language sql
stable
security definer
set search_path = ''
as $function$
  select coalesce(
    (
      select (s.value #>> '{}')::integer
        from public.app_settings as s
       where s.key = p_key
    ),
    p_default
  );
$function$;

revoke all on function private.setting_int(text, integer)
  from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 2. A free pickup has no subscription
-- -----------------------------------------------------------------------------
alter table public.pickups
  alter column subscription_id drop not null;

-- -----------------------------------------------------------------------------
-- 3. request_pickup: paid branch unchanged, free branch added
-- -----------------------------------------------------------------------------
create or replace function public.request_pickup()
returns public.pickups
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id     uuid;
  v_now         timestamptz;
  v_sub         record;
  v_visits      integer;
  v_window_days integer;
  v_window_start timestamptz;
  v_used        bigint;
  v_row         public.pickups;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text, 0)
  );
  v_now := pg_catalog.clock_timestamp();

  select s.id, s.plan_id, s.started_at, s.expires_at
    into v_sub
    from public.user_subscriptions as s
   where s.user_id = v_user_id
     and s.status = 'active'
     and s.started_at <= v_now
     and s.expires_at > v_now
   order by s.started_at desc, s.id desc
   limit 1;

  if found then
    -- Paid branch: exactly as before. visits_per_week, anchored at started_at.
    select p.visits_per_week
      into v_visits
      from public.subscription_plans as p
     where p.id = v_sub.plan_id;

    if not found or v_visits is null then
      raise exception 'This plan has no weekly allowance set'
        using errcode = '22023';
    end if;

    v_window_start := v_sub.started_at
      + (pg_catalog.floor(
           pg_catalog.date_part('epoch', v_now - v_sub.started_at) / 604800
         )::integer * interval '7 days');

    select count(*)
      into v_used
      from public.pickups as pk
     where pk.subscription_id = v_sub.id
       and pk.status <> 'cancelled'
       and pk.requested_at >= v_window_start
       and pk.requested_at < v_window_start + interval '7 days';

    if v_used >= v_visits then
      raise exception 'Weekly allowance used: % of %', v_used, v_visits
        using errcode = '23514';
    end if;

    insert into public.pickups (user_id, subscription_id, status, requested_at)
    values (v_user_id, v_sub.id, 'pending', v_now)
    returning * into v_row;

    return v_row;
  end if;

  -- Free branch: no active paid subscription, so basic applies.
  v_visits := private.setting_int('free_pickups_per_window', 1);
  v_window_days := private.setting_int('free_window_days', 7);
  v_window_start := v_now - pg_catalog.make_interval(days => v_window_days);

  select count(*)
    into v_used
    from public.pickups as pk
   where pk.user_id = v_user_id
     and pk.status <> 'cancelled'
     and pk.requested_at > v_window_start;

  if v_used >= v_visits then
    raise exception 'Free pickup used this week, subscribe for more'
      using errcode = '23514';
  end if;

  insert into public.pickups (user_id, subscription_id, status, requested_at)
  values (v_user_id, null, 'pending', v_now)
  returning * into v_row;

  return v_row;
end;
$function$;

revoke all on function public.request_pickup()
  from public, anon, authenticated, service_role;
grant execute on function public.request_pickup() to authenticated;

-- =============================================================================
-- Proofs. Run on staging. <FREE_ID> is a customer with no paid subscription,
-- <PAID_ID> is a customer with an active paid plan of visits_per_week = 1.
-- =============================================================================
--
-- 0. Baseline:
--    select count(*) from public.pickups
--     where user_id = '<FREE_ID>' and status <> 'cancelled'
--       and requested_at > pg_catalog.now() - interval '7 days';
--    Expect 0 before you start, otherwise move the old rows back first.
--
-- 1. The free customer gets one pickup:
--    begin;
--    select set_config('request.jwt.claims',
--             json_build_object('sub','<FREE_ID>','role','authenticated')::text, true);
--    set local role authenticated;
--    select id, status, subscription_id from public.request_pickup();
--    commit;
--    Expect a pending row with subscription_id null.
--
-- 2. The second is refused, and with the message the app can match:
--    same block again.
--    Expect 23514 'Free pickup used this week, subscribe for more'.
--
-- 3. The window really is rolling, not calendar:
--    update public.pickups set requested_at = requested_at - interval '8 days'
--     where user_id = '<FREE_ID>';
--    then run block 1 again. Expect a new pending row. Roll it back or delete
--    it before the next proof.
--
-- 4. A paid subscriber is unaffected, and does not touch the free allowance:
--    as <PAID_ID>, call request_pickup twice with the claims block.
--    Expect the first to succeed and the second to raise 23514
--    'Weekly allowance used: 1 of 1', which is the old message, not the new one.
--
-- 5. The allowance is data, not code:
--    update public.app_settings set value = '2'::jsonb
--     where key = 'free_pickups_per_window';
--    run block 1 twice as a fresh free customer. Both succeed.
--    Then set it back to '1'.
--
-- 6. Clients cannot read the settings table:
--    as a signed-in customer,
--    select * from public.app_settings;
--    Expect a permission error or zero rows, never the values.
