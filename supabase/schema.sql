-- EduRise Pakistan: initial secure database foundation
-- Run this file in Supabase Dashboard > SQL Editor.
-- Public website uses only the anon/publishable key. Never expose service_role.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  board text check (board in ('Peshawar','Mardan','Swat','Abbottabad','Bannu','Kohat','Malakand','Dera Ismail Khan')),
  class_level smallint check (class_level in (9,10)),
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name, board, class_level)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name',''),
    nullif(new.raw_user_meta_data->>'board',''),
    nullif(new.raw_user_meta_data->>'class_level','')::smallint
  ) on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_edurise on auth.users;
create trigger on_auth_user_created_edurise after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_edurise_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  board text,
  class_level smallint not null check (class_level in (9,10)),
  subject text not null,
  chapter text not null default '',
  file_path text,
  file_url text,
  published boolean not null default false,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  class_level smallint not null check (class_level in (9,10)),
  subject text not null,
  chapter text not null default '',
  prompt text not null,
  options jsonb not null check (jsonb_typeof(options)='array' and jsonb_array_length(options)>=2),
  correct_option smallint not null check (correct_option between 0 and 5),
  explanation text not null default '',
  difficulty text not null default 'medium' check (difficulty in ('easy','medium','hard')),
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.quizzes (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  class_level smallint not null check (class_level in (9,10)),
  subject text not null,
  duration_minutes integer not null default 20 check (duration_minutes between 1 and 240),
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.quiz_questions (
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  position integer not null default 1,
  primary key (quiz_id, question_id)
);

create table if not exists public.quiz_attempts (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes(id),
  student_id uuid not null references public.profiles(id),
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  score numeric(7,2),
  status text not null default 'in_progress' check (status in ('in_progress','submitted','marked')),
  unique (quiz_id, student_id, started_at)
);

create table if not exists public.student_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.quiz_attempts(id) on delete cascade,
  question_id uuid not null references public.questions(id),
  selected_option smallint,
  created_at timestamptz not null default now(),
  unique (attempt_id, question_id)
);

alter table public.profiles enable row level security;
alter table public.resources enable row level security;
alter table public.questions enable row level security;
alter table public.quizzes enable row level security;
alter table public.quiz_questions enable row level security;
alter table public.quiz_attempts enable row level security;
alter table public.student_answers enable row level security;

drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles for select to authenticated
using (id=auth.uid() or public.is_edurise_admin());

drop policy if exists "resources published read" on public.resources;
create policy "resources published read" on public.resources for select to anon, authenticated
using (published=true or public.is_edurise_admin());
drop policy if exists "resources admin manage" on public.resources;
create policy "resources admin manage" on public.resources for all to authenticated
using (public.is_edurise_admin()) with check (public.is_edurise_admin());

-- Deliberately do not grant students direct SELECT access to questions.
-- The correct_option field is an answer key. Student quiz delivery must use
-- a trusted server-side function that omits the answer key until submission.
drop policy if exists "questions published read" on public.questions;
drop policy if exists "questions admin manage" on public.questions;
create policy "questions admin manage" on public.questions for all to authenticated
using (public.is_edurise_admin()) with check (public.is_edurise_admin());

drop policy if exists "quizzes published read" on public.quizzes;
create policy "quizzes published read" on public.quizzes for select to authenticated
using (published=true or public.is_edurise_admin());
drop policy if exists "quizzes admin manage" on public.quizzes;
create policy "quizzes admin manage" on public.quizzes for all to authenticated
using (public.is_edurise_admin()) with check (public.is_edurise_admin());

drop policy if exists "quiz questions visible" on public.quiz_questions;
create policy "quiz questions visible" on public.quiz_questions for select to authenticated
using (exists(select 1 from public.quizzes q where q.id=quiz_id and (q.published or public.is_edurise_admin())));
drop policy if exists "quiz questions admin manage" on public.quiz_questions;
create policy "quiz questions admin manage" on public.quiz_questions for all to authenticated
using (public.is_edurise_admin()) with check (public.is_edurise_admin());

drop policy if exists "attempts own or admin read" on public.quiz_attempts;
create policy "attempts own or admin read" on public.quiz_attempts for select to authenticated
using (student_id=auth.uid() or public.is_edurise_admin());
drop policy if exists "students create own attempts" on public.quiz_attempts;
create policy "students create own attempts" on public.quiz_attempts for insert to authenticated
with check (student_id=auth.uid());
drop policy if exists "students update own attempts" on public.quiz_attempts;
create policy "students update own attempts" on public.quiz_attempts for update to authenticated
using (student_id=auth.uid() and status='in_progress')
with check (student_id=auth.uid());

drop policy if exists "answers own or admin read" on public.student_answers;
create policy "answers own or admin read" on public.student_answers for select to authenticated
using (exists(select 1 from public.quiz_attempts a where a.id=attempt_id and (a.student_id=auth.uid() or public.is_edurise_admin())));
drop policy if exists "answers own attempt write" on public.student_answers;
create policy "answers own attempt write" on public.student_answers for insert to authenticated
with check (exists(select 1 from public.quiz_attempts a where a.id=attempt_id and a.student_id=auth.uid() and a.status='in_progress'));
drop policy if exists "answers own attempt update" on public.student_answers;
create policy "answers own attempt update" on public.student_answers for update to authenticated
using (exists(select 1 from public.quiz_attempts a where a.id=attempt_id and a.student_id=auth.uid() and a.status='in_progress'))
with check (exists(select 1 from public.quiz_attempts a where a.id=attempt_id and a.student_id=auth.uid() and a.status='in_progress'));

-- Promote the intended administrator only after creating their account.
-- Replace the email, then run separately in SQL Editor:
-- update public.profiles p set role='admin'
-- from auth.users u where p.id=u.id and u.email='YOUR_ADMIN_EMAIL';
