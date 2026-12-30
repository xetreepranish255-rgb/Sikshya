-- Role and school separation, enforced by Postgres for every request.

-- ---------- Helpers (security definer, outside the exposed API schema) ----------

create function private.is_super_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.platform_admins where user_id = (select auth.uid()))
$$;

create function private.has_role(p_school uuid, p_role public.app_role) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.memberships m
    join public.schools s on s.id = m.school_id and s.status = 'active'
    where m.school_id = p_school and m.user_id = (select auth.uid())
      and m.role = p_role and m.status = 'active')
$$;

create function private.is_member(p_school uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.memberships m
    join public.schools s on s.id = m.school_id and s.status = 'active'
    where m.school_id = p_school and m.user_id = (select auth.uid()) and m.status = 'active')
$$;

create function private.teaches(p_section uuid, p_subject uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.teaching_assignments t
    where t.section_id = p_section and t.subject_id = p_subject and t.active
      and t.teacher_id = (select auth.uid()) and private.has_role(t.school_id, 'teacher'))
$$;

create function private.teaches_section(p_section uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.teaching_assignments t
    where t.section_id = p_section and t.teacher_id = (select auth.uid()) and t.active
      and private.has_role(t.school_id, 'teacher'))
$$;

create function private.studies_in(p_section uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.enrollments e
    where e.section_id = p_section and e.student_id = (select auth.uid())
      and private.has_role(e.school_id, 'student'))
$$;

create function private.can_ask(p_section uuid, p_subject uuid, p_teacher uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.studies_in(p_section) and exists (
    select 1 from public.teaching_assignments t
    where t.section_id = p_section and t.subject_id = p_subject and t.teacher_id = p_teacher and t.active)
$$;

create function private.can_answer_homework(p_homework uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.homework h
    where h.id = p_homework and h.status = 'published' and private.studies_in(h.section_id))
$$;

create function private.can_review_homework(p_homework uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.homework h
    where h.id = p_homework and private.teaches(h.section_id, h.subject_id))
$$;

create function private.is_reviewed(p_submission uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  -- "redo" reopens the work for the student.
  select exists (select 1 from public.submission_reviews r
                 where r.submission_id = p_submission and r.result <> 'redo')
$$;

create function private.can_read_question(p_question uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.questions q where q.id = p_question and (
      (q.student_id = (select auth.uid()) and private.has_role(q.school_id, 'student'))
      or (q.teacher_id = (select auth.uid()) and private.teaches(q.section_id, q.subject_id))
      or private.has_role(q.school_id, 'school_admin')))
$$;

create function private.can_reply(p_question uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.questions q where q.id = p_question and (
      (q.student_id = (select auth.uid()) and private.has_role(q.school_id, 'student'))
      or (q.teacher_id = (select auth.uid()) and private.teaches(q.section_id, q.subject_id))))
$$;

-- Students see their own teachers' names. They cannot browse other students.
create function private.can_see_profile(p_target uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select p_target = (select auth.uid())
  or exists (
    select 1 from public.memberships t
    where t.user_id = p_target and (
      private.has_role(t.school_id, 'school_admin')
      or (t.role <> 'student' and private.has_role(t.school_id, 'teacher'))))
  or exists (select 1 from public.enrollments e
             where e.student_id = p_target and private.teaches_section(e.section_id))
  or exists (select 1 from public.teaching_assignments a
             where a.teacher_id = p_target and private.studies_in(a.section_id))
  or exists (select 1 from public.school_registrations r
             where r.applicant_id = p_target and private.is_super_admin())
$$;

revoke all on all functions in schema private from public;
grant usage on schema private to authenticated;
grant execute on all functions in schema private to authenticated;

-- ---------- Triggers ----------

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), 'New user'));
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

create function private.mark_question_answered() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.questions q
  set status = case when new.author_id = q.teacher_id
                    then 'answered'::public.question_status
                    else 'open'::public.question_status end
  where q.id = new.question_id;
  return new;
end $$;
create trigger on_question_reply after insert on public.question_replies
  for each row execute function private.mark_question_answered();

create function private.stamp_submission() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  if new.status = 'submitted' then new.submitted_at := now(); end if;
  return new;
end $$;
create trigger on_submission_write before insert or update on public.submissions
  for each row execute function private.stamp_submission();

revoke all on function private.handle_new_user(), private.mark_question_answered(),
  private.stamp_submission() from public, authenticated;

-- ---------- School approval ----------

create function public.decide_school_registration(
  p_registration uuid, p_approve boolean, p_school_code text default null, p_note text default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare r public.school_registrations; v_school uuid;
begin
  if not private.is_super_admin() then
    raise exception 'Only a super administrator can decide' using errcode = '42501';
  end if;
  select * into r from public.school_registrations where id = p_registration for update;
  if not found or r.status <> 'pending' then
    raise exception 'Registration is not pending' using errcode = 'P0001';
  end if;
  if p_approve then
    insert into public.schools (code, name_en, name_ne, kind, iemis_code, province, district, municipality, ward)
    values (p_school_code, r.name_en, r.name_ne, r.kind, r.iemis_code, r.province, r.district, r.municipality, r.ward)
    returning id into v_school;
    insert into public.memberships (school_id, user_id, role, login_id)
    values (v_school, r.applicant_id, 'school_admin', 'ADMIN-1');
  end if;
  update public.school_registrations
  set status = case when p_approve then 'approved'::public.registration_status
                    else 'rejected'::public.registration_status end,
      decision_note = p_note, decided_by = (select auth.uid()), decided_at = now(), school_id = v_school
  where id = p_registration;
  return v_school;
end $$;
revoke all on function public.decide_school_registration(uuid, boolean, text, text) from public, anon;
grant execute on function public.decide_school_registration(uuid, boolean, text, text) to authenticated;

-- ---------- Table privileges: nothing is open by default ----------

revoke all on all tables in schema public from anon, authenticated;

grant select on all tables in schema public to authenticated;
grant update (full_name_ne, language) on public.profiles to authenticated;
grant insert (id, applicant_id, name_en, name_ne, kind, iemis_code, province, district, municipality, ward, contact_phone)
  on public.school_registrations to authenticated;
grant update (weekly_holidays, student_ai_enabled) on public.schools to authenticated;
-- memberships has no write grant: accounts are created by a server function.
grant insert, update, delete on public.student_records, public.academic_years, public.sections,
  public.subjects, public.enrollments, public.teaching_assignments, public.timetable_slots,
  public.curriculum_units, public.bs_months, public.calendar_events, public.lesson_plans,
  public.teaching_diary, public.homework to authenticated;
grant insert, update (revoked_at) on public.guardian_consents to authenticated;
grant insert on public.submissions to authenticated;
grant update (answer, attachment_paths, status) on public.submissions to authenticated;
grant insert, update (result, feedback, reviewed_at) on public.submission_reviews to authenticated;
grant insert (id, school_id, student_id, teacher_id, section_id, subject_id, body)
  on public.questions to authenticated;
grant insert (id, school_id, question_id, author_id, body) on public.question_replies to authenticated;
grant insert (id, school_id, question_id, reporter_id, reason) on public.safety_reports to authenticated;
grant update (resolved_by, resolved_at) on public.safety_reports to authenticated;
grant insert, update, delete on public.device_tokens to authenticated;

-- ---------- Row level security ----------

do $$ declare t record; begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end $$;

create policy read on public.profiles for select to authenticated
  using (private.can_see_profile(id));
create policy edit_own on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy read_self on public.platform_admins for select to authenticated
  using (user_id = (select auth.uid()));

create policy read on public.schools for select to authenticated
  using (private.is_member(id) or private.is_super_admin());
create policy settings on public.schools for update to authenticated
  using (private.has_role(id, 'school_admin')) with check (private.has_role(id, 'school_admin'));

create policy apply on public.school_registrations for insert to authenticated
  with check (applicant_id = (select auth.uid()));
create policy read on public.school_registrations for select to authenticated
  using (applicant_id = (select auth.uid()) or private.is_super_admin());

create policy read on public.memberships for select to authenticated
  using (user_id = (select auth.uid()) or private.has_role(school_id, 'school_admin'));

-- Same rule for each table that only the school office manages.
do $$ declare t text; begin
  foreach t in array array['student_records', 'academic_years', 'sections', 'subjects',
                           'enrollments', 'teaching_assignments', 'timetable_slots', 'guardian_consents'] loop
    execute format('create policy office on public.%I for all to authenticated
      using (private.has_role(school_id, ''school_admin''))
      with check (private.has_role(school_id, ''school_admin''))', t);
  end loop;
  foreach t in array array['academic_years', 'sections', 'subjects', 'teaching_assignments', 'timetable_slots'] loop
    execute format('create policy members_read on public.%I for select to authenticated
      using (private.is_member(school_id))', t);
  end loop;
end $$;
create policy read_related on public.enrollments for select to authenticated
  using (student_id = (select auth.uid()) or private.teaches_section(section_id));
create policy read_own on public.guardian_consents for select to authenticated
  using (student_id = (select auth.uid()));

do $$ declare t text; begin
  foreach t in array array['curriculum_units', 'bs_months'] loop
    execute format('create policy read on public.%I for select to authenticated using (true)', t);
    execute format('create policy manage on public.%I for all to authenticated
      using (private.is_super_admin()) with check (private.is_super_admin())', t);
  end loop;
end $$;

create policy read on public.calendar_events for select to authenticated
  using (school_id is null or private.is_member(school_id));
create policy manage on public.calendar_events for all to authenticated
  using (case when school_id is null then private.is_super_admin()
              else private.has_role(school_id, 'school_admin') end)
  with check (created_by = (select auth.uid()) and
              case when school_id is null then private.is_super_admin()
                   else private.has_role(school_id, 'school_admin') end);

create policy own on public.lesson_plans for all to authenticated
  using (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id))
  with check (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id));
create policy monitor on public.lesson_plans for select to authenticated
  using (private.has_role(school_id, 'school_admin'));

create policy own on public.teaching_diary for all to authenticated
  using (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id))
  with check (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id));
create policy monitor on public.teaching_diary for select to authenticated
  using (private.has_role(school_id, 'school_admin'));

create policy teacher on public.homework for all to authenticated
  using (private.teaches(section_id, subject_id))
  with check (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id));
create policy student_read on public.homework for select to authenticated
  using (status <> 'draft' and private.studies_in(section_id));
create policy monitor on public.homework for select to authenticated
  using (private.has_role(school_id, 'school_admin'));

create policy own_read on public.submissions for select to authenticated
  using (student_id = (select auth.uid()) and private.has_role(school_id, 'student'));
create policy own_insert on public.submissions for insert to authenticated
  with check (student_id = (select auth.uid()) and private.can_answer_homework(homework_id));
create policy own_update on public.submissions for update to authenticated
  using (student_id = (select auth.uid()) and private.can_answer_homework(homework_id)
         and not private.is_reviewed(id))
  with check (student_id = (select auth.uid()));
create policy staff_read on public.submissions for select to authenticated
  using (status = 'submitted' and (private.can_review_homework(homework_id)
         or private.has_role(school_id, 'school_admin')));

create policy read on public.submission_reviews for select to authenticated
  using (exists (select 1 from public.submissions s where s.id = submission_id));
create policy teacher_insert on public.submission_reviews for insert to authenticated
  with check (teacher_id = (select auth.uid()) and exists (
    select 1 from public.submissions s
    where s.id = submission_id and private.can_review_homework(s.homework_id)));
create policy teacher_update on public.submission_reviews for update to authenticated
  using (teacher_id = (select auth.uid()) and exists (
    select 1 from public.submissions s
    where s.id = submission_id and private.can_review_homework(s.homework_id)))
  with check (teacher_id = (select auth.uid()));

create policy read on public.questions for select to authenticated
  using ((student_id = (select auth.uid()) and private.has_role(school_id, 'student'))
         or (teacher_id = (select auth.uid()) and private.teaches(section_id, subject_id))
         or private.has_role(school_id, 'school_admin'));
create policy ask on public.questions for insert to authenticated
  with check (student_id = (select auth.uid()) and private.can_ask(section_id, subject_id, teacher_id));

create policy read on public.question_replies for select to authenticated
  using (private.can_read_question(question_id));
create policy reply on public.question_replies for insert to authenticated
  with check (author_id = (select auth.uid()) and private.can_reply(question_id));

create policy report on public.safety_reports for insert to authenticated
  with check (reporter_id = (select auth.uid()) and private.can_reply(question_id));
create policy office on public.safety_reports for select to authenticated
  using (private.has_role(school_id, 'school_admin'));
create policy resolve on public.safety_reports for update to authenticated
  using (private.has_role(school_id, 'school_admin'))
  with check (private.has_role(school_id, 'school_admin') and resolved_by = (select auth.uid()));

create policy office on public.ai_usage for select to authenticated
  using (private.has_role(school_id, 'school_admin'));
create policy own on public.device_tokens for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
