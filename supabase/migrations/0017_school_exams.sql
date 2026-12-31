-- Marks of a school exam are joined into one marksheet, so every teacher has to
-- mean the same exam. A class test keeps a name of its own.
create type public.exam_kind as enum ('class_test', 'first_terminal', 'second_terminal', 'third_terminal', 'annual');

alter table public.class_tests add column exam public.exam_kind not null default 'class_test';
alter table public.class_tests alter column title set default '';
alter table public.class_tests drop constraint class_tests_title_check;
alter table public.class_tests add constraint class_test_has_name
  check (length(title) <= 120 and (exam <> 'class_test' or length(trim(title)) > 0));
-- A section belongs to one school year, so this allows one of each exam a year.
create unique index one_exam_per_subject on public.class_tests (section_id, subject_id, exam)
  where exam <> 'class_test';
grant insert (exam) on public.class_tests to authenticated;
