-- B.E.G. Quote Builder — database setup for Supabase
-- Run this once in Supabase: SQL Editor → New query → paste → Run.

-- 1. People who can use the app ------------------------------------------
create table if not exists public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  email      text,
  name       text,
  initials   text,
  phone      text,
  role       text not null default 'sales' check (role in ('admin','sales')),
  active     boolean not null default false,          -- false = waiting for admin approval
  created_at timestamptz not null default now()
);

-- Helper checks used by the security rules below
create or replace function public.is_active() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and active);
$$;
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and active and role = 'admin');
$$;

-- New sign-ups get a profile automatically (inactive until approved)
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'name', split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- 2. App data --------------------------------------------------------------
create table if not exists public.products (
  sort        int primary key,
  code        text not null,
  name        text,
  description text,
  list        numeric(12,2),
  category    text
);
create table if not exists public.customers (
  id text primary key, data jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid()
);
create table if not exists public.quotes (
  id text primary key, data jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid()
);
create table if not exists public.meta (
  id text primary key, data jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid()
);

-- 3. Security: only approved (active) users see or change anything ----------
alter table public.profiles  enable row level security;
alter table public.products  enable row level security;
alter table public.customers enable row level security;
alter table public.quotes    enable row level security;
alter table public.meta      enable row level security;

drop policy if exists "profiles read"   on public.profiles;
drop policy if exists "profiles admin"  on public.profiles;
create policy "profiles read"  on public.profiles for select using (id = auth.uid() or public.is_active());
create policy "profiles admin" on public.profiles for update using (public.is_admin()) with check (public.is_admin());

drop policy if exists "products read"  on public.products;
drop policy if exists "products admin" on public.products;
create policy "products read"  on public.products for select using (public.is_active());
create policy "products admin" on public.products for all using (public.is_admin()) with check (public.is_admin());

do $$ declare t text; begin
  foreach t in array array['customers','quotes','meta'] loop
    execute format('drop policy if exists "team access" on public.%I', t);
    execute format('create policy "team access" on public.%I for all using (public.is_active()) with check (public.is_active())', t);
  end loop;
end $$;

-- Function permissions: the sign-up trigger is not callable from outside; the two checks only for signed-in users
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.is_active() from public, anon;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_active() to authenticated;
grant execute on function public.is_admin() to authenticated;

-- Table permissions (newer Supabase projects grant nothing by default; row-level security above still applies)
revoke all on public.profiles, public.products, public.customers, public.quotes, public.meta from anon;
revoke truncate, references, trigger on public.profiles, public.products, public.customers, public.quotes, public.meta from authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.products to authenticated;
grant select, insert, update, delete on public.customers, public.quotes, public.meta to authenticated;

-- 4. Live updates between users ---------------------------------------------
do $$ begin
  begin alter publication supabase_realtime add table public.customers; exception when others then null; end;
  begin alter publication supabase_realtime add table public.quotes;    exception when others then null; end;
  begin alter publication supabase_realtime add table public.meta;      exception when others then null; end;
  begin alter publication supabase_realtime add table public.profiles;  exception when others then null; end;
end $$;
