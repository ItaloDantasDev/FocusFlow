-- ============================================================
-- FocusFlow — Schema SQL para Supabase
-- Execute no SQL Editor do seu projeto Supabase
-- ============================================================

-- Habilitar extensão UUID
create extension if not exists "uuid-ossp";

-- ============================================================
-- TABELA: profiles
-- Complementa auth.users com dados de perfil do usuário
-- ============================================================
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text,
  avatar_url  text,
  created_at  timestamptz default now() not null,
  updated_at  timestamptz default now() not null
);

alter table public.profiles enable row level security;

create policy "Usuário vê apenas seu próprio perfil"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Usuário pode criar seu próprio perfil"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Usuário pode atualizar seu próprio perfil"
  on public.profiles for update
  using (auth.uid() = id);

-- Função que cria o perfil automaticamente quando um usuário se cadastra
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer
as $$
begin
  insert into public.profiles (id, full_name, avatar_url)
  values (
    new.id,
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ============================================================
-- TABELA: categories
-- Categorias/projetos para agrupar tarefas
-- ============================================================
create table public.categories (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid references auth.users(id) on delete cascade not null,
  name        text not null,
  color       text not null default '#a3e635',
  icon        text,
  created_at  timestamptz default now() not null
);

alter table public.categories enable row level security;

create policy "Usuário gerencia suas próprias categorias"
  on public.categories for all
  using (auth.uid() = user_id);

-- Categorias padrão inseridas na criação do perfil
create or replace function public.create_default_categories()
returns trigger
language plpgsql security definer
as $$
begin
  insert into public.categories (user_id, name, color, icon) values
    (new.id, 'Pessoal',       '#a78bfa', 'User'),
    (new.id, 'Trabalho',      '#22d3ee', 'Briefcase'),
    (new.id, 'Estudos',       '#fb923c', 'BookOpen'),
    (new.id, 'Saúde',         '#4ade80', 'Heart');
  return new;
end;
$$;

create trigger on_profile_created
  after insert on public.profiles
  for each row execute procedure public.create_default_categories();

-- ============================================================
-- TABELA: tasks
-- Tarefas do usuário
-- ============================================================
create type public.task_priority as enum ('low', 'medium', 'high', 'urgent');
create type public.task_status   as enum ('todo', 'in_progress', 'done', 'cancelled');

create table public.tasks (
  id           uuid primary key default uuid_generate_v4(),
  user_id      uuid references auth.users(id) on delete cascade not null,
  category_id  uuid references public.categories(id) on delete set null,
  title        text not null,
  description  text,
  status       public.task_status   not null default 'todo',
  priority     public.task_priority not null default 'medium',
  due_date     date,
  completed_at timestamptz,
  created_at   timestamptz default now() not null,
  updated_at   timestamptz default now() not null
);

alter table public.tasks enable row level security;

create policy "Usuário gerencia suas próprias tarefas"
  on public.tasks for all
  using (auth.uid() = user_id);

-- Índices para performance
create index tasks_user_id_idx    on public.tasks(user_id);
create index tasks_status_idx     on public.tasks(status);
create index tasks_due_date_idx   on public.tasks(due_date);
create index tasks_category_idx   on public.tasks(category_id);

-- ============================================================
-- TABELA: pomodoro_sessions
-- Sessões de foco (Pomodoro)
-- ============================================================
create type public.session_type as enum ('focus', 'short_break', 'long_break');

create table public.pomodoro_sessions (
  id           uuid primary key default uuid_generate_v4(),
  user_id      uuid references auth.users(id) on delete cascade not null,
  task_id      uuid references public.tasks(id) on delete set null,
  type         public.session_type not null default 'focus',
  duration_min integer not null default 25,
  started_at   timestamptz not null,
  ended_at     timestamptz,
  completed    boolean not null default false,
  created_at   timestamptz default now() not null
);

alter table public.pomodoro_sessions enable row level security;

create policy "Usuário gerencia suas próprias sessões"
  on public.pomodoro_sessions for all
  using (auth.uid() = user_id);

create index sessions_user_id_idx  on public.pomodoro_sessions(user_id);
create index sessions_task_id_idx  on public.pomodoro_sessions(task_id);
create index sessions_started_idx  on public.pomodoro_sessions(started_at);

-- ============================================================
-- FUNÇÃO: updated_at automático
-- ============================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_tasks_updated_at
  before update on public.tasks
  for each row execute procedure public.set_updated_at();

create trigger set_profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.set_updated_at();

-- ============================================================
-- VIEW: task_stats (estatísticas por usuário)
-- ============================================================
create or replace view public.task_stats as
select
  user_id,
  count(*)                                           as total,
  count(*) filter (where status = 'done')            as completed,
  count(*) filter (where status = 'todo')            as todo,
  count(*) filter (where status = 'in_progress')     as in_progress,
  count(*) filter (where status = 'cancelled')       as cancelled,
  count(*) filter (where due_date < current_date
                    and status not in ('done','cancelled')) as overdue
from public.tasks
group by user_id;
