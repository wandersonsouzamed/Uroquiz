-- UroQuiz: tabelas e regras de acesso. Rode uma vez no Supabase (SQL Editor → New query → Run).

create table if not exists public.cadernos (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  stats      jsonb not null default '{}'::jsonb,
  fav        jsonb not null default '{}'::jsonb,
  cards      jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.sessoes (
  user_id    uuid not null references auth.users(id) on delete cascade,
  sid        text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, sid)
);
create index if not exists sessoes_user_updated on public.sessoes (user_id, updated_at desc);

create table if not exists public.sinalizacoes (
  id         bigint generated always as identity primary key,
  qid        text not null,
  nota       text check (char_length(nota) <= 1500),
  user_id    uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  resolvida  boolean not null default false,
  resposta   text
);

alter table public.cadernos     enable row level security;
alter table public.sessoes      enable row level security;
alter table public.sinalizacoes enable row level security;

-- Cada pessoa só lê e grava o próprio progresso.
drop policy if exists "cadernos do dono" on public.cadernos;
create policy "cadernos do dono" on public.cadernos
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "sessoes do dono" on public.sessoes;
create policy "sessoes do dono" on public.sessoes
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Quem está logado pode enviar sinalizações e ver as próprias.
drop policy if exists "enviar sinalizacao" on public.sinalizacoes;
create policy "enviar sinalizacao" on public.sinalizacoes
  for insert to authenticated with check (user_id = auth.uid() and resolvida = false and resposta is null);

drop policy if exists "ver proprias sinalizacoes" on public.sinalizacoes;
create policy "ver proprias sinalizacoes" on public.sinalizacoes
  for select to authenticated using (user_id = auth.uid());

-- Perfil de cada pessoa (nome e data de nascimento do cadastro), criado sozinho no cadastro.
create table if not exists public.perfis (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  nome        text,
  nascimento  date,
  email       text,
  criado_em   timestamptz not null default now()
);
alter table public.perfis enable row level security;

drop policy if exists "perfil do dono" on public.perfis;
create policy "perfil do dono" on public.perfis
  for select to authenticated using (user_id = auth.uid());

create or replace function public.criar_perfil()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfis (user_id, nome, nascimento, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name'),
    nullif(new.raw_user_meta_data->>'birth_date', '')::date,
    new.email
  )
  on conflict (user_id) do nothing;
  return new;
end $$;

drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users
  for each row execute function public.criar_perfil();

-- Permissões de acesso pela API (necessárias em projetos novos do Supabase).
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.cadernos, public.sessoes to authenticated;
grant select, insert on public.sinalizacoes to authenticated;
grant select on public.perfis to authenticated;
