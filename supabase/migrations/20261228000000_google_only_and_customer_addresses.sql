-- 20261228000000_google_only_and_customer_addresses.sql
--
-- Google is the only way in, and the customer's phone + address live in their
-- own table, collected at subscribe or order time instead of at signup.
--
-- This is the SQL that was run against staging on 2026-12-28, with four edits:
--   1. the begin/commit pair removed, because the CLI already wraps a migration
--      in one transaction and a stray commit can leave the file half applied
--   2. delete, truncate, references and trigger revoked on profiles, which the
--      original left in place from Supabase's default grants
--   3. the address copy made conflict-safe, so a re-run cannot fail on the
--      primary key if the source columns are still there
--   4. the old private.require_customer_address() dropped if a previous version
--      of this change created it
--
-- Everything else is as it ran.

create table if not exists public.customer_addresses (
  user_id uuid primary key references auth.users (id) on delete cascade,
  phone text,
  governorate text,
  city text,
  street text,
  house_number text,
  floor text,
  apartment_number text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint customer_addresses_complete_or_empty_check check (
    (
      phone is not null and pg_catalog.btrim(phone) <> ''
      and governorate is not null and pg_catalog.btrim(governorate) <> ''
      and city is not null and pg_catalog.btrim(city) <> ''
      and street is not null and pg_catalog.btrim(street) <> ''
      and house_number is not null and pg_catalog.btrim(house_number) <> ''
      and floor is not null and pg_catalog.btrim(floor) <> ''
    )
    or
    (
      (phone is null or pg_catalog.btrim(phone) = '')
      and (governorate is null or pg_catalog.btrim(governorate) = '')
      and (city is null or pg_catalog.btrim(city) = '')
      and (street is null or pg_catalog.btrim(street) = '')
      and (house_number is null or pg_catalog.btrim(house_number) = '')
      and (floor is null or pg_catalog.btrim(floor) = '')
      and (apartment_number is null or pg_catalog.btrim(apartment_number) = '')
    )
  )
);

create unique index if not exists customer_addresses_phone_unique_idx
  on public.customer_addresses (pg_catalog.btrim(phone))
  where phone is not null and pg_catalog.btrim(phone) <> '';

alter table public.customer_addresses enable row level security;

drop policy if exists customer_addresses_select_own_or_admin
  on public.customer_addresses;
create policy customer_addresses_select_own_or_admin
  on public.customer_addresses
  for select to authenticated
  using ((select auth.uid()) = user_id or (select private.is_admin()));

drop policy if exists customer_addresses_insert_own
  on public.customer_addresses;
create policy customer_addresses_insert_own
  on public.customer_addresses
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists customer_addresses_update_own
  on public.customer_addresses;
create policy customer_addresses_update_own
  on public.customer_addresses
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists customer_addresses_delete_own
  on public.customer_addresses;
create policy customer_addresses_delete_own
  on public.customer_addresses
  for delete to authenticated
  using ((select auth.uid()) = user_id);

revoke all privileges on table public.customer_addresses
  from public, anon, authenticated;
grant select, insert, update, delete on table public.customer_addresses
  to authenticated;

do $migration$
declare
  v_address_column_count integer;
begin
  select count(*)
    into v_address_column_count
  from information_schema.columns
  where table_schema = 'public'
    and table_name = 'profiles'
    and column_name in (
      'phone',
      'governorate',
      'city',
      'street',
      'house_number',
      'floor',
      'apartment_number'
    );

  if v_address_column_count = 7 then
    if exists (
      select 1
      from public.profiles as p
      where (
        (p.phone is not null and pg_catalog.btrim(p.phone) <> '')
        or (p.governorate is not null and pg_catalog.btrim(p.governorate) <> '')
        or (p.city is not null and pg_catalog.btrim(p.city) <> '')
        or (p.street is not null and pg_catalog.btrim(p.street) <> '')
        or (p.house_number is not null and pg_catalog.btrim(p.house_number) <> '')
        or (p.floor is not null and pg_catalog.btrim(p.floor) <> '')
        or (p.apartment_number is not null and pg_catalog.btrim(p.apartment_number) <> '')
      )
      and not (
        p.phone is not null and pg_catalog.btrim(p.phone) <> ''
        and p.governorate is not null and pg_catalog.btrim(p.governorate) <> ''
        and p.city is not null and pg_catalog.btrim(p.city) <> ''
        and p.street is not null and pg_catalog.btrim(p.street) <> ''
        and p.house_number is not null and pg_catalog.btrim(p.house_number) <> ''
        and p.floor is not null and pg_catalog.btrim(p.floor) <> ''
      )
    ) then
      raise exception
        'Partial profile addresses exist; resolve them before moving address columns';
    end if;

    insert into public.customer_addresses (
      user_id,
      phone,
      governorate,
      city,
      street,
      house_number,
      floor,
      apartment_number
    )
    select
      p.id,
      p.phone,
      p.governorate,
      p.city,
      p.street,
      p.house_number,
      p.floor,
      p.apartment_number
    from public.profiles as p
    where p.phone is not null and pg_catalog.btrim(p.phone) <> ''
      and p.governorate is not null and pg_catalog.btrim(p.governorate) <> ''
      and p.city is not null and pg_catalog.btrim(p.city) <> ''
      and p.street is not null and pg_catalog.btrim(p.street) <> ''
      and p.house_number is not null and pg_catalog.btrim(p.house_number) <> ''
      and p.floor is not null and pg_catalog.btrim(p.floor) <> ''
    on conflict (user_id) do nothing;
  elsif v_address_column_count <> 0 then
    raise exception
      'Only some profile address columns exist; refusing to drop them';
  end if;
end;
$migration$;

alter table public.profiles
  drop column if exists phone,
  drop column if exists governorate,
  drop column if exists city,
  drop column if exists street,
  drop column if exists house_number,
  drop column if exists floor,
  drop column if exists apartment_number;

-- profiles keeps only id, email, full_name, points_balance, role, created_at.
-- A client may read them and may change its own name and email, nothing else.
revoke insert on table public.profiles
  from public, anon, authenticated;
revoke insert (id, email, full_name, points_balance, role, created_at)
  on table public.profiles
  from public, anon, authenticated;

revoke update on table public.profiles
  from public, anon, authenticated;
revoke update (id, email, full_name, points_balance, role, created_at)
  on table public.profiles
  from public, anon, authenticated;
grant update (email, full_name)
  on table public.profiles
  to authenticated;

revoke select on table public.profiles
  from public, anon, authenticated;
revoke select (id, email, full_name, points_balance, role, created_at)
  on table public.profiles
  from public, anon, authenticated;
grant select (id, email, full_name, points_balance, role, created_at)
  on table public.profiles
  to authenticated;

-- Supabase grants everything on a public table by default. Delete is the one
-- that bites: the own-row delete policy is still in place, so a customer could
-- remove their own profile row and then fail every foreign key that points at
-- it, with no way back, because insert is now revoked and the trigger only
-- fires on a new auth user.
revoke delete, truncate, references, trigger on table public.profiles
  from public, anon, authenticated;

drop policy if exists "Users can insert their own profile"
  on public.profiles;

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_full_name text;
begin
  v_full_name := coalesce(
    nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'full_name'), ''),
    nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'name'), ''),
    nullif(
      pg_catalog.btrim(
        pg_catalog.split_part(coalesce(new.email, ''), '@', 1)
      ),
      ''
    ),
    'Customer'
  );

  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, v_full_name)
  on conflict (id) do nothing;

  return new;
end;
$function$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function private.handle_new_user();

revoke execute on function private.handle_new_user()
  from public, anon, authenticated;

insert into public.profiles (id, email, full_name)
select
  u.id,
  u.email,
  coalesce(
    nullif(pg_catalog.btrim(u.raw_user_meta_data ->> 'full_name'), ''),
    nullif(pg_catalog.btrim(u.raw_user_meta_data ->> 'name'), ''),
    nullif(
      pg_catalog.btrim(
        pg_catalog.split_part(coalesce(u.email, ''), '@', 1)
      ),
      ''
    ),
    'Customer'
  )
from auth.users as u
where not exists (
  select 1
  from public.profiles as p
  where p.id = u.id
)
on conflict (id) do nothing;

create or replace function private.customer_address_is_complete(
  p_user_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.customer_addresses as a
    where a.user_id = p_user_id
      and a.phone is not null
      and pg_catalog.btrim(a.phone) <> ''
      and a.governorate is not null
      and pg_catalog.btrim(a.governorate) <> ''
      and a.city is not null
      and pg_catalog.btrim(a.city) <> ''
      and a.street is not null
      and pg_catalog.btrim(a.street) <> ''
      and a.house_number is not null
      and pg_catalog.btrim(a.house_number) <> ''
      and a.floor is not null
      and pg_catalog.btrim(a.floor) <> ''
  );
$function$;

create or replace function private.require_subscription_address()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if new.status in ('pending', 'active')
     and not private.customer_address_is_complete(new.user_id) then
    raise exception
      'Add your delivery address before requesting a subscription'
      using errcode = '22023';
  end if;

  return new;
end;
$function$;

create or replace function private.require_order_address()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if not private.customer_address_is_complete(new.user_id) then
    raise exception
      'Add your delivery address before placing an order'
      using errcode = '22023';
  end if;

  return new;
end;
$function$;

revoke execute on function private.customer_address_is_complete(uuid)
  from public, anon, authenticated;
revoke execute on function private.require_subscription_address()
  from public, anon, authenticated;
revoke execute on function private.require_order_address()
  from public, anon, authenticated;

drop trigger if exists user_subscriptions_require_address
  on public.user_subscriptions;
create trigger user_subscriptions_require_address
  before insert on public.user_subscriptions
  for each row
  execute function private.require_subscription_address();

drop trigger if exists orders_require_address
  on public.orders;
create trigger orders_require_address
  before insert on public.orders
  for each row
  execute function private.require_order_address();

-- An earlier draft of this change used a differently named trigger function.
-- Drop it if it is there, now that nothing points at it.
drop function if exists private.require_customer_address();
