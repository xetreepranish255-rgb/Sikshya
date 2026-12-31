-- Notes and model answers for teachers only. Students, school administrators and
-- signed-out visitors cannot read either table.

create function private.is_teacher() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.memberships m
    join public.schools s on s.id = m.school_id and s.status = 'active'
    where m.user_id = (select auth.uid()) and m.role = 'teacher' and m.status = 'active')
$$;
revoke all on function private.is_teacher() from public;
grant execute on function private.is_teacher() to authenticated;

-- Written for the app, the same for every school.
create table public.ready_notes (
  curriculum_unit_id uuid primary key references public.curriculum_units (id) on delete cascade,
  body jsonb not null,
  verified_by uuid references public.profiles (id),
  verified_at timestamptz
);

-- A teacher's own notes. A note with a question is a question and its answer.
create table public.teaching_notes (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  teacher_id uuid not null references public.profiles (id),
  curriculum_unit_id uuid not null references public.curriculum_units (id),
  question text not null default '' check (length(question) <= 1000),
  body text not null check (length(trim(body)) between 1 and 10000),
  created_at timestamptz not null default now()
);
create index on public.teaching_notes (teacher_id, curriculum_unit_id);
create index on public.teaching_notes (school_id);
create index on public.teaching_notes (curriculum_unit_id);

alter table public.ready_notes enable row level security;
alter table public.teaching_notes enable row level security;
revoke all on public.ready_notes, public.teaching_notes from anon, authenticated;
grant select, insert, update, delete on public.ready_notes to authenticated;
grant select, delete on public.teaching_notes to authenticated;
grant insert (id, school_id, teacher_id, curriculum_unit_id, question, body) on public.teaching_notes to authenticated;
grant update (question, body) on public.teaching_notes to authenticated;

create policy teachers_read on public.ready_notes for select to authenticated
  using (private.is_teacher());
create policy manage on public.ready_notes for all to authenticated
  using (private.is_super_admin()) with check (private.is_super_admin());
create policy own on public.teaching_notes for all to authenticated
  using (teacher_id = (select auth.uid()) and private.has_role(school_id, 'teacher'))
  with check (teacher_id = (select auth.uid()) and private.has_role(school_id, 'teacher'));
