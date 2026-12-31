create table if not exists public.customer_public_feed_state (
  id smallint primary key check (id = 1),
  revision bigint not null default 0,
  updated_at timestamptz not null default now()
);
insert into public.customer_public_feed_state (id, revision)
values (1, 0)
on conflict (id) do nothing;

alter table public.customer_public_feed_state enable row level security;
grant select on public.customer_public_feed_state to anon, authenticated;
drop policy if exists customer_public_feed_state_public_read on public.customer_public_feed_state;
create policy customer_public_feed_state_public_read
on public.customer_public_feed_state
for select to anon, authenticated
using (true);

create or replace function public.bump_customer_public_feed_revision()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  update public.customer_public_feed_state
  set revision = revision + 1,
      updated_at = pg_catalog.now()
  where id = 1;
  return new;
end;
$function$;

revoke all on function public.bump_customer_public_feed_revision() from public;

drop trigger if exists bookings_visibility_realtime_signal on public.bookings;
create trigger bookings_visibility_realtime_signal
after update of hidden_from_customers on public.bookings
for each row
when (old.hidden_from_customers is distinct from new.hidden_from_customers)
execute function public.bump_customer_public_feed_revision();

drop trigger if exists customer_app_updates_publish_realtime_signal on public.customer_app_updates;
create trigger customer_app_updates_publish_realtime_signal
after insert or update of is_published, published_at on public.customer_app_updates
for each row
when (new.is_published = true)
execute function public.bump_customer_public_feed_revision();

do $publication$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'customer_public_feed_state'
  ) then
    alter publication supabase_realtime add table public.customer_public_feed_state;
  end if;
end
$publication$;