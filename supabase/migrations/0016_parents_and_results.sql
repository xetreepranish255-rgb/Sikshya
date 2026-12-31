-- Parents, and test results that only the right family can see.

-- ---------- Parents ----------

-- The school office links a parent to a child after checking who the guardian is.
create table public.guardians (
  school_id uuid not null,
  parent_id uuid not null,
  parent_role public.app_role not null default 'parent' check (parent_role = 'parent'),
  student_id uuid not null,
  student_role public.app_role not null default 'student' check (student_role = 'student'),
  created_at timestamptz not null default now(),
  primary key (school_id, parent_id, student_id),
  foreign key (school_id, parent_id, parent_role)
    references public.memberships (school_id, user_id, role) on delete cascade,
  foreign key (school_id, student_id, student_role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create index on public.guardians (school_id, student_id);

create function private.is_parent_of(p_school uuid, p_student uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.has_role(p_school, 'parent') and exists (
    select 1 from public.guardians g
    where g.school_id = p_school and g.student_id = p_student and g.parent_id = (select auth.uid()))
$$;

-- ---------- Tests and marks ----------

create table public.class_tests (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  teacher_id uuid not null references public.profiles (id),
  section_id uuid not null,
  subject_id uuid not null,
  title text not null check (length(trim(title)) between 1 and 120),
  full_marks smallint not null check (full_marks between 1 and 100),
  held_on date not null,
  -- Families see nothing until the teacher publishes.
  published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (school_id, id),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade
);
create index on public.class_tests (teacher_id, held_on);
create index on public.class_tests (school_id, section_id);
create index on public.class_tests (school_id, subject_id);

create table public.test_marks (
  school_id uuid not null,
  test_id uuid not null,
  student_id uuid not null,
  role public.app_role not null default 'student' check (role = 'student'),
  -- Null means absent. A student without a row has no mark yet.
  marks numeric(4, 1) check (marks >= 0),
  primary key (test_id, student_id),
  foreign key (school_id, test_id) references public.class_tests (school_id, id) on delete cascade,
  foreign key (school_id, student_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create index on public.test_marks (school_id, student_id);
create index on public.test_marks (school_id, test_id);

create function private.owns_test(p_test uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.class_tests t
    where t.id = p_test and t.teacher_id = (select auth.uid()) and private.teaches(t.section_id, t.subject_id))
$$;

create function private.is_published(p_test uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.class_tests t where t.id = p_test and t.published)
$$;

-- True for a published test that the signed-in student, or a child of the
-- signed-in parent, has a mark in.
create function private.family_can_see_test(p_test uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.is_published(p_test) and exists (
    select 1 from public.test_marks m where m.test_id = p_test and (
      (m.student_id = (select auth.uid()) and private.has_role(m.school_id, 'student'))
      or private.is_parent_of(m.school_id, m.student_id)))
$$;

create function private.check_mark() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (
    select 1 from public.class_tests t
    join public.enrollments e on e.section_id = t.section_id and e.student_id = new.student_id
    where t.id = new.test_id and (new.marks is null or new.marks <= t.full_marks)
  ) then
    raise exception 'The mark is above full marks, or the student is not in this class' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger on_mark_write before insert or update on public.test_marks
  for each row execute function private.check_mark();

create function private.check_test() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.test_marks m where m.test_id = new.id and m.marks > new.full_marks) then
    raise exception 'A student already has more than these full marks' using errcode = '23514';
  end if;
  if old.published and not new.published then
    raise exception 'Published marks cannot be hidden again' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger on_test_change before update on public.class_tests
  for each row execute function private.check_test();

revoke all on function private.is_parent_of(uuid, uuid), private.owns_test(uuid), private.is_published(uuid),
  private.family_can_see_test(uuid), private.check_mark(), private.check_test() from public;
grant execute on function private.is_parent_of(uuid, uuid), private.owns_test(uuid), private.is_published(uuid),
  private.family_can_see_test(uuid) to authenticated;

-- ---------- Who may do what ----------

alter table public.guardians enable row level security;
alter table public.class_tests enable row level security;
alter table public.test_marks enable row level security;
revoke all on public.guardians, public.class_tests, public.test_marks from anon, authenticated;
grant select, delete on public.guardians, public.class_tests, public.test_marks to authenticated;
grant insert (school_id, parent_id, student_id) on public.guardians to authenticated;
grant insert (id, school_id, teacher_id, section_id, subject_id, title, full_marks, held_on, published),
  update (title, full_marks, held_on, published) on public.class_tests to authenticated;
grant insert (school_id, test_id, student_id, marks), update (marks) on public.test_marks to authenticated;

create policy office on public.guardians for all to authenticated
  using (private.has_role(school_id, 'school_admin'))
  with check (private.has_role(school_id, 'school_admin'));
create policy read_own on public.guardians for select to authenticated
  using (private.is_parent_of(school_id, student_id) and parent_id = (select auth.uid()));

create policy own on public.class_tests for all to authenticated
  using (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id))
  with check (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id));
create policy monitor on public.class_tests for select to authenticated
  using (private.has_role(school_id, 'school_admin'));
create policy family on public.class_tests for select to authenticated
  using (private.family_can_see_test(id));

create policy own on public.test_marks for all to authenticated
  using (private.owns_test(test_id)) with check (private.owns_test(test_id));
create policy monitor on public.test_marks for select to authenticated
  using (private.has_role(school_id, 'school_admin'));
create policy family on public.test_marks for select to authenticated
  using (private.is_published(test_id) and (
    (student_id = (select auth.uid()) and private.has_role(school_id, 'student'))
    or private.is_parent_of(school_id, student_id)));

-- A parent sees which class their child is in, and notices meant for everyone.
create policy read_child on public.enrollments for select to authenticated
  using (private.is_parent_of(school_id, student_id));
create policy read_parent on public.notices for select to authenticated
  using (audience = 'everyone' and private.has_role(school_id, 'parent'));

-- Names: a parent sees their own children. Teachers see staff, not every parent.
create or replace function private.can_see_profile(p_target uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select p_target = (select auth.uid())
  or exists (
    select 1 from public.memberships t
    where t.user_id = p_target and (
      private.has_role(t.school_id, 'school_admin')
      or (t.role in ('teacher', 'school_admin') and private.has_role(t.school_id, 'teacher'))))
  or exists (select 1 from public.enrollments e
             where e.student_id = p_target and private.teaches_section(e.section_id))
  or exists (select 1 from public.teaching_assignments a
             where a.teacher_id = p_target and private.studies_in(a.section_id))
  or exists (select 1 from public.guardians g
             where g.student_id = p_target and private.is_parent_of(g.school_id, g.student_id))
  or exists (select 1 from public.school_registrations r
             where r.applicant_id = p_target and private.is_super_admin())
$$;
