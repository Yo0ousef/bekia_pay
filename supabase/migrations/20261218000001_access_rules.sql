-- Access rules, part 2 of 2: RLS, policies, the subscription trigger and the profile grants.
-- Generated from the deployed staging project on 2026-12-18.
-- Requires part 1 (private.is_admin, private.set_user_subscription_active_period).

-- ---------------------------------------------------------------------------
-- 1. Row level security on
-- ---------------------------------------------------------------------------
alter table public.favorites            enable row level security;
alter table public.materials            enable row level security;
alter table public.offers               enable row level security;
alter table public.order_items          enable row level security;
alter table public.orders               enable row level security;
alter table public.products             enable row level security;
alter table public.profiles             enable row level security;
alter table public.subscription_plans   enable row level security;
alter table public.user_subscriptions   enable row level security;
alter table public.products_categories  enable row level security;

-- ---------------------------------------------------------------------------
-- 2. Subscription period trigger
-- ---------------------------------------------------------------------------
drop trigger if exists user_subscriptions_set_active_period on public.user_subscriptions;

create trigger user_subscriptions_set_active_period
  before insert or update of status, plan_id on public.user_subscriptions
  for each row
  execute function private.set_user_subscription_active_period();

-- ---------------------------------------------------------------------------
-- 3. Policies
-- ---------------------------------------------------------------------------
create policy "favorites_delete_own" on public.favorites for delete to authenticated using (( SELECT auth.uid() AS uid) = user_id);
create policy "favorites_insert_own" on public.favorites for insert to authenticated with check (( SELECT auth.uid() AS uid) = user_id);
create policy "favorites_select_own" on public.favorites for select to authenticated using (( SELECT auth.uid() AS uid) = user_id);
create policy "favorites_update_own" on public.favorites for update to authenticated using (( SELECT auth.uid() AS uid) = user_id);

create policy "Admins can delete on materials" on public.materials for delete to authenticated using (private.is_admin());
create policy "Admins can insert on materials" on public.materials for insert to authenticated with check (private.is_admin());
create policy "Admins can update on materials" on public.materials for update to authenticated using (private.is_admin());
create policy "Allow public read" on public.materials for select to public using (true);

create policy "Admins can delete offers" on public.offers for delete to authenticated using (private.is_admin());
create policy "Admins can insert offers" on public.offers for insert to authenticated with check (private.is_admin());
create policy "Admins can update offers" on public.offers for update to authenticated using (private.is_admin());
create policy "Authenticated users can read offers" on public.offers for select to authenticated using (true);

create policy "Admins can delete on order_items" on public.order_items for delete to authenticated using (private.is_admin());
create policy "Admins can update on order_items" on public.order_items for update to authenticated using (private.is_admin());
create policy "Users can select order_items" on public.order_items for select to authenticated using ((EXISTS ( SELECT 1
   FROM public.orders o
  WHERE ((o.id = order_items.order_id) AND (o.user_id = ( SELECT auth.uid() AS uid))))));

create policy "Admins can delete on orders" on public.orders for delete to authenticated using (private.is_admin());
create policy "Admins can update on orders" on public.orders for update to authenticated using (private.is_admin());
create policy "Users can read their own orders" on public.orders for select to authenticated using ((user_id = ( SELECT auth.uid() AS uid)));
create policy "Users can select own orders" on public.orders for select to authenticated using ((user_id = ( SELECT auth.uid() AS uid)));

create policy "Admins can delete on products" on public.products for delete to authenticated using (private.is_admin());
create policy "Admins can insert on products" on public.products for insert to authenticated with check (private.is_admin());
create policy "Admins can update on products" on public.products for update to authenticated using (private.is_admin());
create policy "Allow public read" on public.products for select to public using (true);

create policy "Users can delete their own profile" on public.profiles for delete to authenticated using ((auth.uid() = id));
create policy "Users can insert their own profile" on public.profiles for insert to authenticated with check ((auth.uid() = id));
create policy "Users can update their own profile" on public.profiles for update to authenticated using ((auth.uid() = id));
create policy "Users can view their own profile" on public.profiles for select to authenticated using ((auth.uid() = id));

create policy "subscription_plans_admin_full" on public.subscription_plans for all to authenticated using (private.is_admin()) with check (private.is_admin());
create policy "subscription_plans_read_active_only" on public.subscription_plans for select to authenticated using (is_active);

create policy "Users can see their own subscriptions" on public.user_subscriptions for select to public using ((auth.uid() = user_id));
create policy "user_subscriptions_admin_all" on public.user_subscriptions for all to authenticated using (private.is_admin()) with check (private.is_admin());
create policy "user_subscriptions_delete_own_pending" on public.user_subscriptions for delete to authenticated using ((( SELECT auth.uid() AS uid) = user_id) AND (status = 'pending'::text));
create policy "user_subscriptions_select_own" on public.user_subscriptions for select to authenticated using (( SELECT auth.uid() AS uid) = user_id);

-- ---------------------------------------------------------------------------
-- 4. Column-level grants on profiles (the only grants that carry security)
--    role is in the UPDATE grant but NOT the INSERT grant, so a signup payload
--    must omit both role and points_balance: writing either fails on privileges.
-- ---------------------------------------------------------------------------
grant insert (apartment_number, city, email, floor, full_name, governorate, house_number, id, phone, street)
  on public.profiles to authenticated;

grant update (apartment_number, city, email, floor, full_name, governorate, house_number, phone, role, street)
  on public.profiles to authenticated;

grant select (apartment_number, city, created_at, email, floor, full_name, governorate, house_number, id, phone, points_balance, role, street)
  on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- 5. Hardening: no client path may write subscriptions or their periods.
--    RLS already blocks this (no insert/update policy), the revoke removes the
--    privilege too so a future policy cannot quietly open it.
-- ---------------------------------------------------------------------------
revoke insert, update, delete on public.user_subscriptions from authenticated;
revoke insert, update, delete on public.user_subscriptions from anon;

-- ---------------------------------------------------------------------------
-- 6. products_categories
--    Has RLS on and four policies in staging, but its admin policies still use
--    the old inline profiles.role check instead of private.is_admin(). Same
--    answer, two sources of truth, and the inline form only works because the
--    admin can read their own profile row. Repointed here at private.is_admin().
-- ---------------------------------------------------------------------------
create policy "Allow public read" on public.products_categories for select to public using (true);
create policy "Admins can insert on products_categories" on public.products_categories for insert to authenticated with check (private.is_admin());
create policy "Admins can update on products_categories" on public.products_categories for update to authenticated using (private.is_admin());
create policy "Admins can delete on products_categories" on public.products_categories for delete to authenticated using (private.is_admin());
