-- SweetSuite shared voting: run this once in Supabase (SQL Editor > New query > paste > Run).

-- One table holds everything the page shares:
--   votes/<voter id>  each teacher's #i-use-it! taps, tags, standards votes, "how I use it" and reports
--   subs/<voter id>   the apps each teacher has added
--   meta/tags         tag merges and hidden tags (owners only)
create table if not exists public.ss_docs (
  coll       text not null check (coll in ('votes','subs','meta')),
  id         text not null check (char_length(id) <= 64),
  owner      uuid not null default auth.uid(),
  data       jsonb not null check (pg_column_size(data) < 100000),
  updated_at timestamptz not null default now(),
  primary key (coll, id)
);

-- Catalog owners. Add your voter ID (shown at the bottom of the site) to see the Tag cleanup panel.
create table if not exists public.ss_admins (uid uuid primary key);

alter table public.ss_docs   enable row level security;
alter table public.ss_admins enable row level security;  -- no policies: nobody can read or change it from the site

create or replace function public.ss_is_admin() returns boolean
language sql stable security definer set search_path = public as
$$ select exists (select 1 from public.ss_admins where uid = auth.uid()) $$;
grant execute on function public.ss_is_admin() to anon, authenticated;

-- Anyone can read the shared votes.
drop policy if exists "ss read" on public.ss_docs;
create policy "ss read" on public.ss_docs for select using (true);

-- Each visitor can write only their own votes and apps; only owners can write tag cleanup.
drop policy if exists "ss insert" on public.ss_docs;
create policy "ss insert" on public.ss_docs for insert to authenticated
  with check (owner = auth.uid() and (
    (coll in ('votes','subs') and id = auth.uid()::text) or (coll = 'meta' and public.ss_is_admin())));

drop policy if exists "ss update" on public.ss_docs;
create policy "ss update" on public.ss_docs for update to authenticated
  using ((coll in ('votes','subs') and id = auth.uid()::text) or (coll = 'meta' and public.ss_is_admin()))
  with check (owner = auth.uid() and (
    (coll in ('votes','subs') and id = auth.uid()::text) or (coll = 'meta' and public.ss_is_admin())));

create or replace function public.ss_touch() returns trigger language plpgsql as
$$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists ss_touch on public.ss_docs;
create trigger ss_touch before update on public.ss_docs for each row execute function public.ss_touch();

-- Live updates: votes appear for everyone without reloading.
do $$ begin
  alter publication supabase_realtime add table public.ss_docs;
exception when duplicate_object then null; end $$;
