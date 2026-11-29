Is stock decremented atomically, or read first then written?

Read first (SELECT ... FOR UPDATE), then updated with a relative expression (quantity\_available = quantity\_available - v\_quantity) inside the same transaction lock (update public.products / set quantity\_available = quantity\_available - v\_quantity).



Are the points debit and the order insert in the same transaction?

Yes, both run inside the single create\_order PL/pgSQL function transaction (insert into public.orders (user\_id, total\_points, status) and update public.profiles / set points\_balance = points\_balance - v\_total\_points::integer).



Can points go negative?

No in create\_order (if v\_user\_points < v\_total\_points then raises an exception before debiting, though profiles.points\_balance itself is not shown with a DB CHECK constraint here; refunds in cancel\_order\_and\_delete only add v\_points after checking v\_points >= 0).



Can one cancel refund twice?

No, because cancel\_order\_and\_delete deletes the order row (delete from public.orders as o / where o.id = p\_order\_id), so a second call fails with raise exception 'Order not found'; (if not found then).



Does ownership come from auth.uid(), or from a user id passed in?

From auth.uid() (v\_user\_id uuid := auth.uid(); in both create\_order and cancel\_order\_and\_delete; no user ID parameter is accepted).

