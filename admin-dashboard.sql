-- SOLE HOUSE Admin Dashboard access and order management
-- 1) Replace the email below with the EXACT email used to sign in to the admin dashboard.
-- 2) Run this entire script once in Supabase SQL Editor.
-- 3) Never put a Supabase secret/service_role key in browser code.

create table if not exists public.admin_users (
  email text primary key,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;

-- Add your own admin email. Replace the sample email before running.
insert into public.admin_users (email)
values ('YOUR_ADMIN_EMAIL@example.com')
on conflict (email) do nothing;

-- Admins can only read the allowlist row matching their signed-in email.
drop policy if exists "Admins can read own admin record" on public.admin_users;
create policy "Admins can read own admin record"
on public.admin_users for select to authenticated
using (email = (auth.jwt() ->> 'email'));
grant select on public.admin_users to authenticated;

-- Only allowlisted admins can read and update order records.
drop policy if exists "Admins can read orders" on public.orders;
create policy "Admins can read orders"
on public.orders for select to authenticated
using (exists (select 1 from public.admin_users a where a.email = (auth.jwt() ->> 'email')));

drop policy if exists "Admins can update orders" on public.orders;
create policy "Admins can update orders"
on public.orders for update to authenticated
using (exists (select 1 from public.admin_users a where a.email = (auth.jwt() ->> 'email')))
with check (exists (select 1 from public.admin_users a where a.email = (auth.jwt() ->> 'email')));
grant select, update on public.orders to authenticated;
