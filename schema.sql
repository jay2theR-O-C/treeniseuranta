-- Treeniseuranta: yhteinen salasana ilman käyttäjätilejä.
-- Taulut ovat erillisessä skeemassa, johon sivulta ei pääse suoraan. Käyttö vain alla olevien funktioiden kautta.
create schema if not exists treeni;
revoke all on schema treeni from public, anon, authenticated;

create table if not exists treeni.asetus (
  yksi boolean primary key default true check (yksi),
  salasana text not null,               -- bcrypt-tiiviste, ei selkokielinen
  vaaria int not null default 0,        -- väärät yritykset nykyisessä jaksossa
  jakso timestamptz not null default now()
);
create table if not exists treeni.avaimet (tiiviste text primary key, luotu timestamptz not null default now());
create table if not exists treeni.docs (
  id text primary key check (char_length(id) between 1 and 80),
  t bigint not null,
  data jsonb not null check (octet_length(data::text) <= 50000)
);
alter table treeni.asetus enable row level security;
alter table treeni.avaimet enable row level security;
alter table treeni.docs enable row level security;

create or replace function treeni.tarkista(avain text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if avain is null or not exists (select 1 from treeni.avaimet a
    where a.tiiviste = encode(extensions.digest(avain, 'sha256'), 'hex')) then
    raise exception 'vaara_avain';
  end if;
end $$;

-- Salasana vaihdetaan pitkään satunnaiseen avaimeen, jonka puhelin muistaa.
-- Enintään 10 väärää yritystä 10 minuutissa. Jo avatut puhelimet toimivat silti.
create or replace function public.treeni_avaa(salasana text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare s treeni.asetus; uusi text;
begin
  select * into s from treeni.asetus a where a.yksi for update;
  if not found then return jsonb_build_object('ok', false, 'syy', 'asetus'); end if;
  if s.jakso < now() - interval '10 minutes' then
    update treeni.asetus a set vaaria = 0, jakso = now() where a.yksi; s.vaaria := 0;
  end if;
  if s.vaaria >= 10 then return jsonb_build_object('ok', false, 'syy', 'odota'); end if;
  if s.salasana is distinct from extensions.crypt(left(lower(trim(coalesce(treeni_avaa.salasana, ''))), 72), s.salasana) then
    update treeni.asetus a set vaaria = s.vaaria + 1 where a.yksi;
    return jsonb_build_object('ok', false, 'syy', 'vaara');
  end if;
  uusi := encode(extensions.gen_random_bytes(32), 'hex');
  insert into treeni.avaimet(tiiviste) values (encode(extensions.digest(uusi, 'sha256'), 'hex'));
  return jsonb_build_object('ok', true, 'avain', uusi);
end $$;

create or replace function public.treeni_hae(avain text) returns jsonb
language plpgsql security definer set search_path = '' as $$
begin
  perform treeni.tarkista(avain);
  return (select coalesce(jsonb_agg(jsonb_build_object('id', d.id, 't', d.t, 'data', d.data)), '[]'::jsonb) from treeni.docs d);
end $$;

create or replace function public.treeni_tallenna(avain text, rivit jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform treeni.tarkista(avain);
  if jsonb_typeof(rivit) <> 'array' or jsonb_array_length(rivit) > 100 then raise exception 'liikaa_riveja'; end if;
  if (select count(*) from treeni.docs) > 5000 then raise exception 'taynna'; end if;
  insert into treeni.docs(id, t, data)
    select r->>'id', (r->>'t')::bigint, r->'data' from jsonb_array_elements(rivit) r
  on conflict (id) do update set t = excluded.t, data = excluded.data
    where excluded.t >= treeni.docs.t;  -- uusin voittaa
end $$;

create or replace function public.treeni_poista(avain text, tunnisteet text[]) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform treeni.tarkista(avain);
  delete from treeni.docs d where d.id = any(tunnisteet);
end $$;

revoke all on function treeni.tarkista(text), public.treeni_avaa(text), public.treeni_hae(text), public.treeni_tallenna(text, jsonb), public.treeni_poista(text, text[]) from public, anon, authenticated;
grant execute on function public.treeni_avaa(text), public.treeni_hae(text), public.treeni_tallenna(text, jsonb), public.treeni_poista(text, text[]) to anon;
