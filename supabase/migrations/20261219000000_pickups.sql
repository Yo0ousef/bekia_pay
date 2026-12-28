-- 20261219000000_pickups.sql
--
-- Day 16: pickup requests.
--   1. one subscription guard, in one place, instead of two overlapping triggers
--   2. the pickups table, owner-read only
--   3. request_pickup(), serialized per user, with the weekly allowance
--
-- This is the SQL that ran against staging on 2026-12-28, with these changes:
--   * the second unique index on (user_id) where status = 'active' is not here;
--     ux_user_active_subscription already does exactly that
--   * the pending guard moved into the function, so the old
--     user_subscriptions_one_current_per_user trigger and its public function
--     can be dropped instead of running alongside the new one
--   * begin/commit removed, because the CLI wraps a migration in one transaction
--   * drop trigger if exists before each create trigger, so a re-run is safe
--
-- Everything is safe to run twice.

-- ---------------------------------------------------------------------------
-- 1. One guard for "one live subscription per user"
-- ---------------------------------------------------------------------------
create or replace function private.enforce_one_current_subscription_per_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_now timestamptz;
  v_old_lock bigint;
  v_new_lock bigint;
begin
  v_now := pg_catalog.clock_timestamp();
  v_new_lock := pg_catalog.hashtextextended(new.user_id::text, 0);

  -- Same advisory key as request_pickup(), so a subscription change and a
  -- pickup request for one user cannot interleave.
  if tg_op = 'UPDATE' and old.user_id is distinct from new.user_id then
    v_old_lock := pg_catalog.hashtextextended(old.user_id::text, 0);
    if v_old_lock <= v_new_lock then
      perform pg_catalog.pg_advisory_xact_lock(v_old_lock);
      perform pg_catalog.pg_advisory_xact_lock(v_new_lock);
    else
      perform pg_catalog.pg_advisory_xact_lock(v_new_lock);
      perform pg_catalog.pg_advisory_xact_lock(v_old_lock);
    end if;
  else
    perform pg_catalog.pg_advisory_xact_lock(v_new_lock);
  end if;

  if new.status in ('pending', 'active') then
    -- A stale active row is not a blocker: retire it first.
    update public.user_subscriptions as s
       set status = 'expired', updated_at = v_now
     where s.user_id = new.user_id
       and s.status = 'active'
       and (s.expires_at is null or s.expires_at <= v_now)
       and s.id is distinct from new.id;

    if exists (
      select 1
        from public.user_subscriptions as s
       where s.user_id = new.user_id
         and s.id is distinct from new.id
         and (
           s.status = 'pending'
           or (s.status = 'active' and s.expires_at > v_now)
         )
    ) then
      raise exception 'User already has a pending request or active subscription'
        using errcode = '23505';
    end if;
  end if;

  return new;
end;
$function$;

revoke all on function private.enforce_one_current_subscription_per_user()
  from public, anon, authenticated, service_role;

drop trigger if exists user_subscriptions_one_current_per_user
  on public.user_subscriptions;
drop trigger if exists user_subscriptions_enforce_one_current
  on public.user_subscriptions;

create trigger user_subscriptions_enforce_one_current
  before insert or update on public.user_subscriptions
  for each row
  execute function private.enforce_one_current_subscription_per_user();

-- The old public function has nothing pointing at it any more.
drop function if exists public.enforce_one_current_subscription_per_user();

-- ---------------------------------------------------------------------------
-- 2. Pickup requests
-- ---------------------------------------------------------------------------
create table if not exists public.pickups (
  id uuid primary key default pg_catalog.gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  subscription_id uuid not null references public.user_subscriptions (id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'completed', 'cancelled')),
  requested_at timestamptz not null default pg_catalog.now(),
  completed_at timestamptz,
  points_awarded integer,
  created_at timestamptz not null default pg_catalog.now()
);

create index if not exists pickups_user_requested_at_idx
  on public.pickups (user_id, requested_at desc);
create index if not exists pickups_subscription_requested_at_idx
  on public.pickups (subscription_id, requested_at);

alter table public.pickups enable row level security;

drop policy if exists pickups_select_own on public.pickups;
create policy pickups_select_own
  on public.pickups
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

-- A client reads its own pickups and nothing else. Only the definer function
-- writes, and service_role keeps full access for the collector side.
revoke all on table public.pickups from public, anon, authenticated;
grant select on table public.pickups to authenticated;
grant all on table public.pickups to service_role;

-- ---------------------------------------------------------------------------
-- 3. request_pickup()
-- ---------------------------------------------------------------------------
create or replace function public.request_pickup()
returns public.pickups
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid;
  v_now timestamptz;
  v_sub record;
  v_visits integer;
  v_window_start timestamptz;
  v_used bigint;
  v_row public.pickups;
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

  if not found then
    raise exception 'No active subscription' using errcode = '22023';
  end if;

  select p.visits_per_week
    into v_visits
    from public.subscription_plans as p
   where p.id = v_sub.plan_id;

  if not found or v_visits is null then
    raise exception 'This plan has no weekly allowance set' using errcode = '22023';
  end if;

  -- Anchored seven-day blocks beginning at the subscription's started_at.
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
end;
$function$;

revoke all on function public.request_pickup()
  from public, anon, authenticated, service_role;
grant execute on function public.request_pickup() to authenticated;
