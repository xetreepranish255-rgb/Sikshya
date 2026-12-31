-- News from the school office to its own teachers and students.

create type public.notice_audience as enum ('everyone', 'teachers', 'students');

create table public.notices (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  audience public.notice_audience not null,
  title text not null check (length(trim(title)) between 1 and 120),
  body text not null check (length(trim(body)) between 1 and 3000),
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now()
);
create index on public.notices (school_id, created_at desc);
create index on public.notices (created_by);

alter table public.notices enable row level security;
revoke all on public.notices from anon, authenticated;
-- No update: a posted notice is deleted and written again, so nobody finds that
-- what they read has changed.
grant select, delete on public.notices to authenticated;
grant insert (id, school_id, audience, title, body, created_by) on public.notices to authenticated;

create policy read on public.notices for select to authenticated using (
  private.has_role(school_id, 'school_admin')
  or (audience in ('everyone', 'teachers') and private.has_role(school_id, 'teacher'))
  or (audience in ('everyone', 'students') and private.has_role(school_id, 'student')));
create policy post on public.notices for insert to authenticated
  with check (created_by = (select auth.uid()) and private.has_role(school_id, 'school_admin'));
create policy remove on public.notices for delete to authenticated
  using (private.has_role(school_id, 'school_admin'));
