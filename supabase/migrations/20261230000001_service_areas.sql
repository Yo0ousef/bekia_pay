-- 20261230000001_service_areas.sql
--
-- Day 21, part 2: an address must name a place you actually serve.
--
-- The app starts in selected districts, so a free-text governorate and city
-- accept requests that cannot be fulfilled. This adds the list the app will
-- load into two dropdowns, links each address to it, and refuses anything that
-- is not on the list or is switched off.
--
-- Three pieces:
--   1. public.service_areas: the list, dashboard-written, readable by signed-in
--      customers so the dropdown can load it
--   2. customer_addresses.service_area_id, nullable so rows written before
--      today keep working
--   3. a trigger that refuses an unavailable area, refuses a complete address
--      with no area, and stores governorate and city from the chosen area
--
-- The trigger preserves the stored names when the area itself does not change,
-- so renaming an area later never rewrites an address that was already saved.
--
-- Order matters: the backfill runs before the trigger and before the
-- replacement check constraint, because legacy rows have an address and no
-- area until they are linked, and the trigger refuses exactly that on a new
-- choice.
--
-- Applied to staging on 2026-12-30 with all eight proofs passing. begin/commit
-- are not in this file because the CLI wraps a migration in one transaction.
-- Safe to run twice.

-- ---------------------------------------------------------------------------
-- 1. The supported places
-- ---------------------------------------------------------------------------
create table if not exists public.service_areas (
  id uuid primary key default pg_catalog.gen_random_uuid(),
  governorate text not null,
  area text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default pg_catalog.now(),
  updated_at timestamptz not null default pg_catalog.now(),
  constraint service_areas_governorate_not_blank
    check (pg_catalog.btrim(governorate) <> ''),
  constraint service_areas_area_not_blank
    check (pg_catalog.btrim(area) <> '')
);

create unique index if not exists service_areas_governorate_area_key
  on public.service_areas (pg_catalog.btrim(governorate), pg_catalog.btrim(area));

create index if not exists service_areas_active_idx
  on public.service_areas (governorate, area)
  where is_active;

alter table public.service_areas enable row level security;

-- A signed-in customer reads the active list for the dropdown. An admin reads
-- everything, because the collector has to see the areas it serves.
drop policy if exists service_areas_select_active_or_admin on public.service_areas;
create policy service_areas_select_active_or_admin
  on public.service_areas
  for select
  to authenticated
  using (is_active or (select private.is_admin()));

-- No insert, update or delete policy: only the dashboard writes this table.
revoke all on table public.service_areas from public, anon, authenticated;
grant select on table public.service_areas to authenticated;

-- ---------------------------------------------------------------------------
-- 2. The address points at a supported place
-- ---------------------------------------------------------------------------
alter table public.customer_addresses
  add column if not exists service_area_id uuid
    references public.service_areas (id) on delete restrict;

create index if not exists customer_addresses_service_area_idx
  on public.customer_addresses (service_area_id);

-- ---------------------------------------------------------------------------
-- 3. Bring the rows that already exist onto the list, switched off
-- ---------------------------------------------------------------------------
-- Any area that already appears in a saved address is added as inactive, so it
-- exists for the customer who typed it and cannot be chosen by anyone new.
-- Activate the ones you actually serve from the dashboard.
insert into public.service_areas (governorate, area, is_active)
select distinct
       pg_catalog.btrim(ca.governorate),
       pg_catalog.btrim(ca.city),
       false
  from public.customer_addresses as ca
 where ca.service_area_id is null
   and ca.governorate is not null and pg_catalog.btrim(ca.governorate) <> ''
   and ca.city is not null and pg_catalog.btrim(ca.city) <> ''
on conflict do nothing;

update public.customer_addresses as ca
   set service_area_id = sa.id
  from public.service_areas as sa
 where ca.service_area_id is null
   and pg_catalog.btrim(ca.governorate) = pg_catalog.btrim(sa.governorate)
   and pg_catalog.btrim(ca.city) = pg_catalog.btrim(sa.area);

-- ---------------------------------------------------------------------------
-- 4. The completeness rule, restated
-- ---------------------------------------------------------------------------
-- The old check counted governorate and city as required, and from here on
-- those two are written by the trigger from the chosen area. Left alone, a
-- customer who picks their area before typing a street would satisfy neither
-- branch and get a check violation. The replacement says what was meant: a row
-- is either entirely empty, or it has an area behind it.
--
-- Runs after the backfill for the same reason the trigger does: until the
-- legacy rows are linked, they have an address and no area.
alter table public.customer_addresses
  drop constraint if exists customer_addresses_complete_or_empty_check;

alter table public.customer_addresses
  drop constraint if exists customer_addresses_area_or_empty_check;

alter table public.customer_addresses
  add constraint customer_addresses_area_or_empty_check check (
    service_area_id is not null
    or (
      (phone is null or pg_catalog.btrim(phone) = '')
      and (governorate is null or pg_catalog.btrim(governorate) = '')
      and (city is null or pg_catalog.btrim(city) = '')
      and (street is null or pg_catalog.btrim(street) = '')
      and (house_number is null or pg_catalog.btrim(house_number) = '')
      and (floor is null or pg_catalog.btrim(floor) = '')
      and (apartment_number is null or pg_catalog.btrim(apartment_number) = '')
    )
  );

-- ---------------------------------------------------------------------------
-- 5. Refuse what cannot be served, and snapshot the names
--
-- Deliberately created AFTER the backfill above. The backfill moves legacy
-- rows from a null area to an inactive one, which is exactly what this trigger
-- refuses for a new choice, so creating it first would make the migration fail
-- on its own data.
-- ---------------------------------------------------------------------------
create or replace function private.check_customer_address_area()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_area     text;
  v_gov      text;
  v_active   boolean;
  v_complete boolean;
  v_is_new   boolean;
begin
  if tg_op = 'INSERT' then
    v_is_new := true;
  else
    v_is_new := (new.service_area_id is distinct from old.service_area_id);
  end if;

  if new.service_area_id is not null then
    if tg_op = 'UPDATE' and not v_is_new then
      -- Preserve the saved names when an area is renamed later.
      new.governorate := old.governorate;
      new.city := old.city;
    else
      select sa.governorate, sa.area, sa.is_active
        into v_gov, v_area, v_active
        from public.service_areas as sa
       where sa.id = new.service_area_id;

      if not found then
        raise exception 'Unknown service area' using errcode = '22023';
      end if;

      if v_is_new and not v_active then
        raise exception 'This area is not available yet' using errcode = '22023';
      end if;

      new.governorate := v_gov;
      new.city := v_area;
    end if;
  end if;

  v_complete :=
    new.phone is not null and pg_catalog.btrim(new.phone) <> ''
    and new.street is not null and pg_catalog.btrim(new.street) <> ''
    and new.house_number is not null and pg_catalog.btrim(new.house_number) <> ''
    and new.floor is not null and pg_catalog.btrim(new.floor) <> '';

  if v_complete and new.service_area_id is null then
    raise exception 'Choose your area from the list' using errcode = '22023';
  end if;

  return new;
end;
$function$;

revoke all on function private.check_customer_address_area()
  from public, anon, authenticated;

drop trigger if exists customer_addresses_check_area on public.customer_addresses;
create trigger customer_addresses_check_area
  before insert or update on public.customer_addresses
  for each row
  execute function private.check_customer_address_area();
