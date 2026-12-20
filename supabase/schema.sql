-- PayQuest database schema for Supabase
-- Run once in Supabase: SQL Editor > New query > paste > Run.

-- 1. Trainers: users allowed to add or delete learning links
create table if not exists public.trainers (
  user_id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.trainers enable row level security;
drop policy if exists "read own trainer row" on public.trainers;
create policy "read own trainer row" on public.trainers
  for select to authenticated using (auth.uid() = user_id);

create or replace function public.is_trainer() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.trainers where user_id = auth.uid());
$$;

-- 2. Learning links attached to each game step
create table if not exists public.links (
  id text primary key,
  node text not null check (char_length(node) <= 40),
  title text not null check (char_length(title) between 1 and 200),
  url text not null check (url ~ '^https://' and char_length(url) <= 2000),
  at bigint,
  created_by uuid default auth.uid() references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.links enable row level security;
drop policy if exists "everyone reads links" on public.links;
create policy "everyone reads links" on public.links
  for select to anon, authenticated using (true);
drop policy if exists "trainers add links" on public.links;
create policy "trainers add links" on public.links
  for insert to authenticated with check (public.is_trainer());
drop policy if exists "trainers edit links" on public.links;
create policy "trainers edit links" on public.links
  for update to authenticated using (public.is_trainer()) with check (public.is_trainer());
drop policy if exists "trainers delete links" on public.links;
create policy "trainers delete links" on public.links
  for delete to authenticated using (public.is_trainer());

-- 3. Learner progress (XP and cleared scenarios), one row per user
create table if not exists public.progress (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  xp integer not null default 0 check (xp >= 0),
  log jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.progress enable row level security;
drop policy if exists "own progress" on public.progress;
create policy "own progress" on public.progress
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 4. Make someone a trainer (after they have created an account in PayQuest):
-- insert into public.trainers (user_id)
--   select id from auth.users where email = 'trainer@example.com';
