-- Liquid Chat schema. Run in Supabase SQL editor. RLS protects every table;
-- the app ships only the anon key.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  email text, created_at timestamptz not null default now());
create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  title text not null default '', last_message text,
  created_by uuid references auth.users(id), updated_at timestamptz not null default now());
create table if not exists public.conversation_participants (
  conversation_id uuid references public.conversations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  primary key (conversation_id, user_id));
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null default auth.uid() references auth.users(id),
  body text not null check (char_length(body) between 1 and 4000),
  created_at timestamptz not null default now());
create table if not exists public.calls (
  id uuid primary key default gen_random_uuid(),
  caller_id uuid default auth.uid() references auth.users(id),
  peer_name text not null, is_video boolean not null default false,
  started_at timestamptz not null default now());
alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_participants enable row level security;
alter table public.messages enable row level security;
alter table public.calls enable row level security;
create policy "own profile" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "participant conversations" on public.conversations for select using (
  exists (select 1 from public.conversation_participants p where p.conversation_id = id and p.user_id = auth.uid()));
create policy "create conversation" on public.conversations for insert with check (auth.uid() = created_by);
create policy "own participation" on public.conversation_participants for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "participant messages read" on public.messages for select using (
  exists (select 1 from public.conversation_participants p where p.conversation_id = messages.conversation_id and p.user_id = auth.uid()));
create policy "participant messages send" on public.messages for insert with check (
  auth.uid() = sender_id and exists (select 1 from public.conversation_participants p
    where p.conversation_id = messages.conversation_id and p.user_id = auth.uid()));
create policy "own calls" on public.calls for all using (auth.uid() = caller_id) with check (auth.uid() = caller_id);
