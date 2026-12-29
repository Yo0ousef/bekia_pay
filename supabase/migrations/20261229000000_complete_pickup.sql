-- 20261229000000_complete_pickup.sql
--
-- Day 20: completing a pickup and paying the points.
--
-- Before this, nothing credited points. public.pickups had a points_awarded
-- column that nothing read, and public.profiles.points_balance was only written
-- by create_order (debit) and cancel_order_and_delete (refund). Setting
-- points_awarded in the dashboard therefore moved no balance.
--
-- Three pieces:
--   1. private.stamp_and_freeze_pickup() validates and stamps completion, and
--      freezes a completed row so its status and points can never change.
--   2. private.credit_pickup_points() credits profiles.points_balance on the
--      move into 'completed'. A trigger rather than only an RPC, because
--      pickups are also completed from the dashboard.
--   3. public.complete_pickup() is the collector's supported path: one call,
--      one transaction, an admin check, and the same trigger credits.
--
-- Exactly once comes from the status transition, not from a lookup: the credit
-- fires only when status moves into 'completed', and a completed row is frozen.
--
-- Collectors are other people with the app installed, so this is granted to
-- authenticated behind private.is_admin(), never service_role: a service key
-- inside a collector APK would bypass every policy in the database.
--
-- Applied to staging on 2026-12-29 and proven there. begin/commit are not in
-- this file because the CLI wraps a migration in one transaction.
--
-- Everything is safe to run twice.

-- ---------------------------------------------------------------------------
-- 1. Validate, stamp and freeze
-- ---------------------------------------------------------------------------
create or replace function private.stamp_and_freeze_pickup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.status = 'completed' then
      raise exception 'A pickup must start as pending before it can be completed'
        using errcode = '23514';
    end if;
    if new.points_awarded is not null and new.points_awarded < 0 then
      raise exception 'points_awarded cannot be negative'
        using errcode = '23514';
    end if;
    return new;
  end if;

  if old.status = 'completed' then
    if new.status is distinct from old.status then
      raise exception 'A completed pickup cannot change its status'
        using errcode = '23514';
    end if;
    if new.points_awarded is distinct from old.points_awarded then
      raise exception 'A completed pickup cannot change its points'
        using errcode = '23514';
    end if;
    return new;
  end if;

  if new.points_awarded is not null and new.points_awarded < 0 then
    raise exception 'points_awarded cannot be negative'
      using errcode = '23514';
  end if;

  if new.status = 'completed' then
    if old.status <> 'pending' then
      raise exception 'Only a pending pickup can be completed'
        using errcode = '23514';
    end if;
    if new.points_awarded is null then
      raise exception 'points_awarded is required when completing a pickup'
        using errcode = '23514';
    end if;
    new.completed_at := coalesce(new.completed_at, pg_catalog.now());
  end if;

  return new;
end;
$$;

revoke all on function private.stamp_and_freeze_pickup()
  from public, anon, authenticated, service_role;

drop trigger if exists pickups_stamp_and_freeze on public.pickups;
create trigger pickups_stamp_and_freeze
  before insert or update on public.pickups
  for each row
  execute function private.stamp_and_freeze_pickup();

-- ---------------------------------------------------------------------------
-- 2. Credit the balance on the move into completed
-- ---------------------------------------------------------------------------
create or replace function private.credit_pickup_points()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_rows integer;
begin
  if new.points_awarded > 0 then
    update public.profiles
       set points_balance = points_balance + new.points_awarded
     where id = new.user_id;

    get diagnostics v_rows = row_count;
    if v_rows <> 1 then
      raise exception 'Could not credit pickup points: profile row not found'
        using errcode = '23503';
    end if;
  end if;
  return null;
end;
$$;

revoke all on function private.credit_pickup_points()
  from public, anon, authenticated, service_role;

drop trigger if exists pickups_credit_points on public.pickups;
create trigger pickups_credit_points
  after update on public.pickups
  for each row
  when (new.status = 'completed' and old.status is distinct from 'completed')
  execute function private.credit_pickup_points();

-- ---------------------------------------------------------------------------
-- 3. The collector's one call
-- ---------------------------------------------------------------------------
create or replace function public.complete_pickup(
  p_pickup_id uuid,
  p_points integer
)
returns public.pickups
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.pickups;
begin
  if auth.uid() is null or not coalesce(private.is_admin(), false) then
    raise exception 'Not allowed to complete pickups' using errcode = '42501';
  end if;

  if p_points is null or p_points < 0 then
    raise exception 'points must be zero or positive' using errcode = '22023';
  end if;

  update public.pickups
     set status = 'completed',
         points_awarded = p_points,
         completed_at = coalesce(completed_at, pg_catalog.now())
   where id = p_pickup_id
     and status = 'pending'
   returning * into v_row;

  if v_row.id is null then
    raise exception 'Pickup not found or not pending' using errcode = '22023';
  end if;

  return v_row;
end;
$$;

revoke all on function public.complete_pickup(uuid, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.complete_pickup(uuid, integer)
  to authenticated;

-- ---------------------------------------------------------------------------
-- 4. Grants and policies for the collector
-- ---------------------------------------------------------------------------
-- Policies narrow access but do not grant it. An admin can update the status
-- and the points of a pickup, and nothing else: user_id, the subscription and
-- the timestamps stay out of reach.
revoke update on table public.pickups from authenticated;
revoke update (id, user_id, subscription_id, status, requested_at, completed_at, points_awarded, created_at)
  on table public.pickups from authenticated;
grant update (status, points_awarded) on table public.pickups to authenticated;

-- A collector signed in as an admin needs to read and update pickups that are
-- not its own. Service role would bypass RLS; an authenticated admin does not.
drop policy if exists pickups_select_admin on public.pickups;
create policy pickups_select_admin
  on public.pickups
  for select
  to authenticated
  using ((select private.is_admin()));

drop policy if exists pickups_update_admin on public.pickups;
create policy pickups_update_admin
  on public.pickups
  for update
  to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));
