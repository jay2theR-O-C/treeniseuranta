-- Aja kerran: Supabase > SQL Editor > New query > Run
create table if not exists public.treeni_docs (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null check (char_length(id) <= 80),
  t bigint not null,
  data jsonb not null check (octet_length(data::text) <= 50000),
  primary key (user_id, id)
);

-- Jokainen näkee ja muuttaa vain omia rivejään
alter table public.treeni_docs enable row level security;
revoke all on public.treeni_docs from anon, authenticated;
grant select, insert, update, delete on public.treeni_docs to authenticated;

drop policy if exists "omat rivit" on public.treeni_docs;
create policy "omat rivit" on public.treeni_docs
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Vanhempi tieto toiselta laitteelta ei korvaa uudempaa
create or replace function public.treeni_uusin_voittaa() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.t < old.t then return null; end if;
  return new;
end $$;
drop trigger if exists uusin_voittaa on public.treeni_docs;
create trigger uusin_voittaa before update on public.treeni_docs
  for each row execute function public.treeni_uusin_voittaa();
