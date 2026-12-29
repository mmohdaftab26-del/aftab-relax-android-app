-- Founder-controlled Customer App update publishing.
create table if not exists public.customer_app_updates (
  id uuid primary key default gen_random_uuid(),
  version text not null,
  notes text not null,
  apk_url text not null,
  is_required boolean not null default false,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  published_at timestamptz
);

alter table public.customer_app_updates enable row level security;

drop policy if exists customer_app_updates_public_published_read on public.customer_app_updates;
create policy customer_app_updates_public_published_read
  on public.customer_app_updates
  for select
  to anon, authenticated
  using (is_published = true);

drop policy if exists customer_app_updates_founder_all on public.customer_app_updates;
create policy customer_app_updates_founder_all
  on public.customer_app_updates
  for all
  to authenticated
  using (public.is_aftab_founder())
  with check (public.is_aftab_founder());

grant select on public.customer_app_updates to anon, authenticated;
grant insert, update, delete on public.customer_app_updates to authenticated;
