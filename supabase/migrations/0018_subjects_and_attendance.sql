-- Each school chooses the subjects of a class, and teachers take attendance.

-- ---------- Subjects of a class ----------

create table public.grade_subjects (
  school_id uuid not null,
  grade smallint not null check (grade between 0 and 12),
  subject_id uuid not null,
  credit_hours smallint not null check (credit_hours between 1 and 10),
  -- Only some students take it, so a missing mark does not hold back the GPA.
  optional boolean not null default false,
  primary key (school_id, grade, subject_id),
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade
);
create index on public.grade_subjects (school_id, subject_id);

-- Marks must never disappear because a subject was deleted.
alter table public.class_tests drop constraint class_tests_school_id_subject_id_fkey;
alter table public.class_tests add constraint class_tests_school_id_subject_id_fkey
  foreign key (school_id, subject_id) references public.subjects (school_id, id);

create function private.keep_marked_subject() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.schools s where s.id = old.school_id) and exists (
    select 1 from public.class_tests t
    join public.sections c on c.id = t.section_id and c.grade = old.grade
    where t.school_id = old.school_id and t.subject_id = old.subject_id
  ) then
    raise exception 'This subject already has marks' using errcode = '23503';
  end if;
  return old;
end $$;
create trigger on_grade_subject_delete before delete on public.grade_subjects
  for each row execute function private.keep_marked_subject();

-- ---------- Attendance ----------

create type public.presence as enum ('present', 'absent', 'leave');

create table public.attendance (
  school_id uuid not null,
  section_id uuid not null,
  student_id uuid not null,
  role public.app_role not null default 'student' check (role = 'student'),
  day date not null,
  presence public.presence not null,
  taken_by uuid not null references public.profiles (id),
  primary key (student_id, section_id, day),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, student_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create index on public.attendance (section_id, day);
create index on public.attendance (school_id, day);
create index on public.attendance (school_id, student_id);
create index on public.attendance (taken_by);

create function private.check_attendance() returns trigger
language plpgsql security definer set search_path = '' as $$
declare today date := (now() at time zone 'Asia/Kathmandu')::date;
begin
  if new.day > today or new.day < today - 7 then
    raise exception 'Attendance is for today and the past 7 days' using errcode = '23514';
  end if;
  if exists (select 1 from public.schools s
             where s.id = new.school_id and extract(isodow from new.day)::smallint = any (s.weekly_holidays)) then
    raise exception 'This day is a weekly holiday' using errcode = '23514';
  end if;
  if not exists (select 1 from public.enrollments e
                 where e.section_id = new.section_id and e.student_id = new.student_id) then
    raise exception 'The student is not in this class' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger on_attendance_write before insert or update on public.attendance
  for each row execute function private.check_attendance();

revoke all on function private.keep_marked_subject(), private.check_attendance() from public;

-- ---------- Who may do what ----------

alter table public.grade_subjects enable row level security;
alter table public.attendance enable row level security;
revoke all on public.grade_subjects, public.attendance from anon, authenticated;
grant select, insert, delete, update (credit_hours, optional) on public.grade_subjects to authenticated;
grant select, insert (school_id, section_id, student_id, day, presence, taken_by),
  update (presence, taken_by) on public.attendance to authenticated;

create policy office on public.grade_subjects for all to authenticated
  using (private.has_role(school_id, 'school_admin'))
  with check (private.has_role(school_id, 'school_admin'));
create policy members_read on public.grade_subjects for select to authenticated
  using (private.is_member(school_id));

-- Any teacher of the class. The name of whoever wrote last is kept.
create policy teacher_read on public.attendance for select to authenticated
  using (private.teaches_section(section_id));
create policy teacher_take on public.attendance for insert to authenticated
  with check (taken_by = (select auth.uid()) and private.teaches_section(section_id));
create policy teacher_correct on public.attendance for update to authenticated
  using (private.teaches_section(section_id))
  with check (taken_by = (select auth.uid()) and private.teaches_section(section_id));
create policy monitor on public.attendance for select to authenticated
  using (private.has_role(school_id, 'school_admin'));
create policy family on public.attendance for select to authenticated
  using ((student_id = (select auth.uid()) and private.has_role(school_id, 'student'))
         or private.is_parent_of(school_id, student_id));
