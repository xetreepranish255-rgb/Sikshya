-- Two schools, real roles, every important rule tried from both sides.
\set ON_ERROR_STOP on
\set QUIET on
create schema t;
grant usage on schema t to authenticated, anon;
create sequence t.passed;
grant usage on sequence t.passed to authenticated, anon;

create function t.u(n int) returns uuid language sql immutable as
  $$ select ('00000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $$;
create function t.ok(cond boolean, label text) returns void language plpgsql as $$
begin
  if cond is not true then raise exception 'FAILED: %', label; end if;
  perform nextval('t.passed'); raise notice 'ok  %', label;
end $$;
create function t.denied(cmd text, label text) returns void language plpgsql as $$
declare n bigint;
begin
  begin execute cmd; get diagnostics n = row_count;
  exception when insufficient_privilege or foreign_key_violation or check_violation or unique_violation then
    perform t.ok(true, label || ' [' || sqlstate || ']'); return;
  end;
  perform t.ok(n = 0, label || ' [0 rows]');
end $$;
create function t.login(n int) returns void language sql as
  $$ select set_config('request.jwt.claim.sub', t.u(n)::text, false) $$;
grant execute on all functions in schema t to authenticated, anon;

-- 1 super | 10 head A, 11 teacher A science, 12 teacher A maths, 13 student 9A, 14 student 9A, 15 student 10A
-- 20 head B, 21 teacher B, 23 student B
insert into auth.users select t.u(n), jsonb_build_object('full_name', 'User ' || n)
from unnest(array[1,10,11,12,13,14,15,20,21,23]) n;
insert into platform_admins values (t.u(1));

-- Registration and approval, through the real API path
set role authenticated;
select t.login(10);
insert into school_registrations (id, applicant_id, name_en, name_ne, kind, iemis_code, province, district, municipality, ward, contact_phone)
values (t.u(100), t.u(10), 'Namuna School', 'नमुना विद्यालय', 'community', '100000001', 'Koshi', 'Jhapa', 'Shivasatakshi', 5, '9800000001');
select t.denied(format('select decide_school_registration(%L, true, %L)', t.u(100), 'NAMUNA01'), 'applicant cannot approve own school');
select t.denied(format('update school_registrations set status = ''approved'' where id = %L', t.u(100)), 'applicant cannot edit status');
select t.denied(format('insert into school_registrations (applicant_id, name_en, name_ne, kind, iemis_code, province, district, municipality, ward, contact_phone)
  values (%L, ''Copy'', ''Copy'', ''private'', ''100000001'', ''x'', ''x'', ''x'', 1, ''9800000001'')', t.u(10)), 'duplicate pending IEMIS code');
select t.login(20);
select t.ok((select count(*) from school_registrations) = 0, 'other applicants cannot see the registration');
insert into school_registrations (id, applicant_id, name_en, name_ne, kind, iemis_code, province, district, municipality, ward, contact_phone)
values (t.u(200), t.u(20), 'Udaharan Academy', 'उदाहरण एकेडेमी', 'private', '200000002', 'Koshi', 'Ilam', 'Ilam', 2, '9800000002');
select t.login(1);
select t.ok(decide_school_registration(t.u(100), true, 'NAMUNA01') is not null, 'super admin approves school A');
select t.ok(decide_school_registration(t.u(200), true, 'UDAHARAN') is not null, 'super admin approves school B');
reset role;
select id as a from schools where code = 'NAMUNA01' \gset
select id as b from schools where code = 'UDAHARAN' \gset
insert into memberships (school_id, user_id, role, login_id) values
 (:'a', t.u(11), 'teacher', 'T-1'), (:'a', t.u(12), 'teacher', 'T-2'),
 (:'a', t.u(13), 'student', 'S-1'), (:'a', t.u(14), 'student', 'S-2'), (:'a', t.u(15), 'student', 'S-3'),
 (:'b', t.u(21), 'teacher', 'T-1'), (:'b', t.u(23), 'student', 'S-1');

-- Heads set up classes
set role authenticated;
select t.login(10);
insert into academic_years (id, school_id, bs_year, starts_on, ends_on, is_current) values (t.u(300), :'a', 2083, '2026-04-14', '2027-04-13', true);
insert into sections (id, school_id, academic_year_id, grade, name) values (t.u(301), :'a', t.u(300), 9, 'A'), (t.u(302), :'a', t.u(300), 10, 'A');
insert into subjects (id, school_id, name_en, name_ne) values (t.u(311), :'a', 'Science', 'विज्ञान'), (t.u(312), :'a', 'Mathematics', 'गणित');
insert into enrollments (school_id, section_id, student_id) values (:'a', t.u(301), t.u(13)), (:'a', t.u(301), t.u(14)), (:'a', t.u(302), t.u(15));
insert into teaching_assignments (school_id, section_id, subject_id, teacher_id) values (:'a', t.u(301), t.u(311), t.u(11)), (:'a', t.u(301), t.u(312), t.u(12));
insert into student_records (school_id, student_id, date_of_birth) values (:'a', t.u(13), '2012-01-01');
insert into guardian_consents (school_id, student_id, kind, guardian_name, guardian_relation, recorded_by) values (:'a', t.u(13), 'account', 'G', 'mother', t.u(10));
select t.denied(format('insert into enrollments (school_id, section_id, student_id) values (%L, %L, %L)', :'a', t.u(301), t.u(23)), 'cannot enrol a student of another school');
select t.denied(format('insert into teaching_assignments (school_id, section_id, subject_id, teacher_id) values (%L, %L, %L, %L)', :'a', t.u(302), t.u(311), t.u(13)), 'cannot assign a student as teacher');
select t.denied(format('insert into sections (school_id, academic_year_id, grade, name) values (%L, %L, 9, ''Z'')', :'b', t.u(300)), 'head A cannot create a class in school B');
select t.denied(format('insert into memberships (school_id, user_id, role, login_id) values (%L, %L, ''school_admin'', ''X'')', :'b', t.u(10)), 'no one can create memberships from the app');
select t.denied(format('update schools set status = ''active'', code = ''HACK1'' where id = %L', :'a'), 'head cannot change school code or status');
update schools set weekly_holidays = '{6,7}' where id = :'a';
select t.ok((select weekly_holidays = '{6,7}' from schools where id = :'a'), 'head can set weekly holidays');
select t.login(20);
insert into academic_years (id, school_id, bs_year, starts_on, ends_on) values (t.u(400), :'b', 2083, '2026-04-14', '2027-04-13');
insert into sections (id, school_id, academic_year_id, grade, name) values (t.u(401), :'b', t.u(400), 9, 'A');
insert into subjects (id, school_id, name_en, name_ne) values (t.u(411), :'b', 'Science', 'विज्ञान');
insert into enrollments (school_id, section_id, student_id) values (:'b', t.u(401), t.u(23));
insert into teaching_assignments (school_id, section_id, subject_id, teacher_id) values (:'b', t.u(401), t.u(411), t.u(21));

-- Teacher
select t.login(11);
insert into lesson_plans (school_id, teacher_id, section_id, subject_id, title, starts_on, ends_on, ai_generated) values (:'a', t.u(11), t.u(301), t.u(311), 'Pressure', '2026-12-30', '2026-12-30', true);
insert into homework (id, school_id, teacher_id, section_id, subject_id, title, instructions, due_at, status) values
 (t.u(501), :'a', t.u(11), t.u(301), t.u(311), 'Inertia', 'Three examples', '2026-12-31', 'published'),
 (t.u(502), :'a', t.u(11), t.u(301), t.u(311), 'Unfinished', 'Not ready', '2027-01-05', 'draft');
select t.denied(format('insert into homework (school_id, teacher_id, section_id, subject_id, title, instructions, due_at) values (%L, %L, %L, %L, ''Wrong'', ''x'', now())', :'a', t.u(11), t.u(301), t.u(312)), 'teacher cannot set homework for a subject they do not teach');
select t.ok((select count(*) from profiles where id in (t.u(13), t.u(14))) = 2, 'teacher sees names of students they teach');
select t.ok((select count(*) from profiles where id in (t.u(15), t.u(23))) = 0, 'teacher does not see other classes or schools');
select t.ok((select count(*) from student_records) = 0, 'teacher does not see dates of birth');

-- Student
select t.login(13);
select t.ok((select count(*) from homework) = 1, 'student sees published homework only');
select t.ok((select count(*) from lesson_plans) = 0, 'student cannot read lesson plans');
select t.ok((select array_agg(id order by id) from profiles) = array[t.u(11), t.u(12), t.u(13)], 'student sees self and own teachers, not classmates');
insert into submissions (id, school_id, homework_id, student_id, answer, status) values (t.u(601), :'a', t.u(501), t.u(13), 'Dust on cloth', 'submitted');
select t.denied(format('insert into submissions (id, school_id, homework_id, student_id, answer) values (%L, %L, %L, %L, ''again'')', t.u(601), :'a', t.u(501), t.u(13)), 'offline retry does not duplicate a submission');
select t.denied(format('insert into submissions (school_id, homework_id, student_id) values (%L, %L, %L)', :'a', t.u(501), t.u(14)), 'student cannot submit as a classmate');
select t.denied(format('insert into submission_reviews (submission_id, school_id, teacher_id, result) values (%L, %L, %L, ''understood'')', t.u(601), :'a', t.u(13)), 'student cannot review own work');
insert into questions (id, school_id, student_id, teacher_id, section_id, subject_id, body) values (t.u(701), :'a', t.u(13), t.u(11), t.u(301), t.u(311), 'Why do we lean forward?');
select t.denied(format('insert into questions (school_id, student_id, teacher_id, section_id, subject_id, body) values (%L, %L, %L, %L, %L, ''Hello maths'')', :'a', t.u(13), t.u(12), t.u(301), t.u(311)), 'student cannot ask a teacher outside their subject');
select t.denied(format('insert into questions (school_id, student_id, teacher_id, section_id, subject_id, body) values (%L, %L, %L, %L, %L, ''Hello other'')', :'a', t.u(13), t.u(21), t.u(301), t.u(311)), 'student cannot ask a teacher of another school');
select t.denied(format('update questions set status = ''answered'' where id = %L', t.u(701)), 'student cannot change question status');
select t.denied(format('insert into questions (school_id, student_id, teacher_id, section_id, subject_id, body) values (%L, %L, %L, %L, %L, ''Call me 98 1234-5678'')', :'a', t.u(13), t.u(11), t.u(301), t.u(311)), 'mobile number in a question is refused');

select t.login(14);
select t.ok((select count(*) from submissions) + (select count(*) from questions) = 0, 'classmate sees neither the work nor the question');
select t.denied(format('insert into question_replies (school_id, question_id, author_id, body) values (%L, %L, %L, ''hi'')', :'a', t.u(701), t.u(14)), 'classmate cannot join the conversation');
select t.login(15);
select t.ok((select count(*) from homework) = 0, 'student of another class sees no homework');
select t.login(12);
select t.ok((select count(*) from submissions) + (select count(*) from questions) = 0, 'another subject teacher sees neither');

-- Review and reply
select t.login(11);
select t.ok((select count(*) from submissions) = 1, 'subject teacher sees the submission');
insert into question_replies (school_id, question_id, author_id, body) values (:'a', t.u(701), t.u(11), 'Inertia.');
select t.denied(format('insert into question_replies (school_id, question_id, author_id, body) values (%L, %L, %L, ''९८१२३४५६७८ मा फोन गर'')', :'a', t.u(701), t.u(11)), 'mobile number in Nepali digits is refused');
insert into question_replies (school_id, question_id, author_id, body) values (:'a', t.u(701), t.u(11), 'Light travels 299792458 m in one second.');
select t.ok((select count(*) from question_replies) = 2, 'ordinary large numbers are allowed');
select t.ok((select status = 'answered' from questions where id = t.u(701)), 'reply marks the question answered');
select t.denied(format('insert into submission_reviews (submission_id, school_id, teacher_id, result) values (%L, %L, %L, ''redo'')', t.u(601), :'a', t.u(11)), 'redo without feedback is refused');
insert into submission_reviews (submission_id, school_id, teacher_id, result, feedback) values (t.u(601), :'a', t.u(11), 'redo', 'Add two more');
select t.denied(format('delete from homework where id = %L', t.u(501)), 'homework with student work cannot be deleted');
delete from homework where id = t.u(502);
select t.ok((select count(*) from homework where id = t.u(502)) = 0, 'homework nobody has started can be deleted');
select t.login(13);
update submissions set answer = 'Dust, bus, coin', status = 'submitted' where id = t.u(601);
select t.ok((select answer from submissions where id = t.u(601)) = 'Dust, bus, coin', 'redo reopens the work for the student');
select t.ok((select s.submitted_at > r.reviewed_at from submissions s join submission_reviews r on r.submission_id = s.id), 'work handed in again is waiting for review');
select t.login(11);
update submission_reviews set result = 'understood' where submission_id = t.u(601);
select t.login(13);
select t.ok((select result = 'understood' from submission_reviews), 'student sees the feedback');
select t.denied(format('update submissions set answer = ''changed'' where id = %L', t.u(601)), 'student cannot change reviewed work');

-- Reports go to the school office only
select t.login(14);
select t.denied(format('insert into safety_reports (school_id, question_id, reporter_id, reason) values (%L, %L, %L, ''spam'')', :'a', t.u(701), t.u(14)), 'an outsider cannot report a conversation');
select t.login(13);
insert into safety_reports (school_id, question_id, reporter_id, reason) values (:'a', t.u(701), t.u(13), 'Rude reply');
select t.login(11);
select t.ok((select count(*) from safety_reports) = 0, 'a teacher cannot see that they were reported');
select t.login(10);
update safety_reports set resolved_by = t.u(10), resolved_at = now();
select t.ok((select resolved_at is not null from safety_reports), 'the head can see and close a report');
select t.denied(format('insert into question_replies (school_id, question_id, author_id, body) values (%L, %L, %L, ''hi'')', :'a', t.u(701), t.u(10)), 'the head reads conversations but does not write in them');

-- Supervision and separation
select t.login(10);
select t.ok((select count(*) from questions) = 1 and (select count(*) from question_replies) = 2, 'head can supervise conversations');
select t.login(20);
select t.ok((select count(*) from schools) = 1, 'head B sees only school B');
select t.ok((select count(*) from questions) + (select count(*) from submissions) + (select count(*) from homework) + (select count(*) from lesson_plans)
  + (select count(*) from guardian_consents) + (select count(*) from student_records) = 0, 'head B sees nothing from school A');
select t.login(1);
select t.ok((select count(*) from questions) + (select count(*) from submissions) + (select count(*) from student_records) = 0, 'super admin cannot read children''s work');
select t.denied(format('insert into calendar_events (kind, title_en, title_ne, starts_on, ends_on, created_by) values (''holiday'', ''Rumour'', ''x'', ''2027-01-15'', ''2027-01-15'', %L)', t.u(1)), 'national holiday without a source is refused');
insert into calendar_events (kind, title_en, title_ne, starts_on, ends_on, created_by, source_url, verified_by, verified_at)
values ('holiday', 'Sample holiday', 'नमुना बिदा', '2027-01-15', '2027-01-15', t.u(1), 'https://example.org/notice', t.u(1), now());
select t.login(23);
select t.ok((select count(*) from calendar_events) = 1, 'every school sees a verified national holiday');
select t.ok((select sum(days) = 365 and max(starts_on + days) = '2027-04-14' from bs_months where bs_year = 2083), 'BS 2083 has 365 days and ends 13 April 2027');
select t.ok((select starts_on from bs_months where bs_year = 2083 and bs_month = 9) = '2026-12-16', '1 Poush 2083 is 16 December 2026');

select t.ok((select count(*) = 140 and count(distinct (grade, subject_name_en)) = 10 from curriculum_units where grade > 8 and edition_bs = 2078), 'all 140 official units are loaded');
select t.ok((select count(*) = 89 and count(distinct subject_name_en) = 6 and sum(teaching_hours) = 896 from curriculum_units where grade = 8 and edition_bs = 2077), 'all 89 Grade 8 units are loaded');
select t.ok((select count(*) = 248 and count(distinct (grade, subject_name_en)) = 18 from curriculum_units where grade between 5 and 7), 'all 248 units of Grades 5 to 7 are loaded');
select t.ok((select sum(teaching_hours) = 1538 from curriculum_units where grade > 8), 'official teaching hours add up');
select t.denied('update curriculum_units set teaching_hours = 1 returning 1', 'school users cannot change the curriculum');

-- Teaching notes: teachers only, and a teacher's own notes stay their own
select id as unit from curriculum_units where grade = 9 and subject_name_en = 'Science' and unit_no = 7 \gset
select t.login(11);
select t.ok((select count(*) = 216 from ready_notes), 'teacher reads the notes of all 216 units');
select t.ok((select count(*) = 216 from ready_notes where jsonb_array_length(exam) > 0), 'exam practice is loaded for all 216 units');
select t.ok((select sum(jsonb_array_length(topics)) = 830 and bool_and(jsonb_array_length(topics) = jsonb_array_length(u.contents))
  from ready_notes r join curriculum_units u on u.id = r.curriculum_unit_id), 'every topic of every unit is explained');
insert into teaching_notes (id, school_id, teacher_id, curriculum_unit_id, question, body)
values (t.u(700), :'a', t.u(11), :'unit', 'What is inertia?', 'My answer');
update teaching_notes set body = 'Better answer' where id = t.u(700);
select t.ok((select body from teaching_notes) = 'Better answer', 'teacher edits own note');
select t.denied(format('insert into teaching_notes (school_id, teacher_id, curriculum_unit_id, body) values (%L, %L, %L, ''x'')', :'b', t.u(11), :'unit'), 'teacher cannot write notes in another school');
select t.denied('update ready_notes set body = ''{}''', 'teacher cannot change the ready notes');
select t.login(12);
select t.ok((select count(*) from teaching_notes) = 0, 'another teacher cannot see them');
select t.denied(format('insert into teaching_notes (school_id, teacher_id, curriculum_unit_id, body) values (%L, %L, %L, ''x'')', :'a', t.u(11), :'unit'), 'nobody writes notes as someone else');
select t.login(13);
select t.ok((select count(*) from ready_notes) + (select count(*) from teaching_notes) = 0, 'student cannot read notes or answers');
select t.denied(format('insert into teaching_notes (school_id, teacher_id, curriculum_unit_id, body) values (%L, %L, %L, ''x'')', :'a', t.u(13), :'unit'), 'student cannot write notes');
select t.login(10);
select t.ok((select count(*) from ready_notes) + (select count(*) from teaching_notes) = 0, 'school administrator cannot read teacher notes');

-- Notices
select t.login(10);
insert into notices (school_id, audience, title, body, created_by) values
 (:'a', 'everyone', 'All', 'x', t.u(10)), (:'a', 'teachers', 'Staff', 'x', t.u(10)), (:'a', 'students', 'Pupils', 'x', t.u(10));
select t.ok((select count(*) from notices) = 3, 'head sees every notice of the school');
select t.denied(format('insert into notices (school_id, audience, title, body, created_by) values (%L, ''everyone'', ''x'', ''x'', %L)', :'b', t.u(10)), 'head cannot post in another school');
select t.denied(format('insert into notices (school_id, audience, title, body, created_by) values (%L, ''everyone'', ''x'', ''x'', %L)', :'a', t.u(11)), 'nobody posts as someone else');
select t.denied('update notices set body = ''changed''', 'a posted notice cannot be changed');
select t.login(11);
select t.ok((select array_agg(title order by title) from notices) = '{All,Staff}', 'teacher sees notices for everyone and teachers');
select t.denied(format('insert into notices (school_id, audience, title, body, created_by) values (%L, ''everyone'', ''x'', ''x'', %L)', :'a', t.u(11)), 'teacher cannot post a notice');
select t.denied('delete from notices', 'teacher cannot delete a notice');
select t.login(13);
select t.ok((select array_agg(title order by title) from notices) = '{All,Pupils}', 'student sees notices for everyone and students');
select t.denied(format('insert into notices (school_id, audience, title, body, created_by) values (%L, ''everyone'', ''x'', ''x'', %L)', :'a', t.u(13)), 'student cannot post a notice');
select t.login(20);
select t.ok((select count(*) from notices) = 0, 'another school sees none of them');
select t.denied('delete from notices', 'another school cannot delete them');
select t.login(10);
delete from notices where title = 'Staff';
select t.ok((select count(*) from notices) = 2, 'head deletes a notice');

-- Parents and results: 16 is the parent of student 13, 17 of student 14, 24 is a parent in school B
reset role;
insert into auth.users select t.u(n), jsonb_build_object('full_name', 'Parent ' || n) from unnest(array[16,17,24]) n;
insert into memberships (school_id, user_id, role, login_id) values
 (:'a', t.u(16), 'parent', 'P-1'), (:'a', t.u(17), 'parent', 'P-2'), (:'b', t.u(24), 'parent', 'P-1');
set role authenticated;
select t.login(10);
insert into guardians (school_id, parent_id, student_id) values (:'a', t.u(16), t.u(13)), (:'a', t.u(17), t.u(14));
select t.denied(format('insert into guardians (school_id, parent_id, student_id) values (%L, %L, %L)', :'a', t.u(24), t.u(13)), 'a parent of another school cannot be linked');
select t.denied(format('insert into guardians (school_id, parent_id, student_id) values (%L, %L, %L)', :'a', t.u(11), t.u(13)), 'a teacher account cannot be linked as a parent');
select t.login(16);
select t.denied(format('insert into guardians (school_id, parent_id, student_id) values (%L, %L, %L)', :'a', t.u(16), t.u(14)), 'a parent cannot link themselves to a child');
select t.login(11);
insert into class_tests (id, school_id, teacher_id, section_id, subject_id, title, full_marks, held_on) values
 (t.u(801), :'a', t.u(11), t.u(301), t.u(311), 'Terminal', 50, '2026-12-01');
insert into test_marks (school_id, test_id, student_id, marks) values (:'a', t.u(801), t.u(13), 38.5), (:'a', t.u(801), t.u(14), null);
select t.denied(format('update test_marks set marks = 51 where student_id = %L', t.u(13)), 'a mark above full marks is refused');
select t.denied('update class_tests set full_marks = 30', 'full marks cannot drop below a given mark');
select t.denied(format('insert into test_marks (school_id, test_id, student_id, marks) values (%L, %L, %L, 5)', :'a', t.u(801), t.u(15)), 'a student of another class cannot get a mark');
select t.denied(format('insert into class_tests (school_id, teacher_id, section_id, subject_id, title, full_marks, held_on) values (%L, %L, %L, %L, ''x'', 50, ''2026-12-01'')', :'a', t.u(11), t.u(301), t.u(312)), 'teacher cannot make a test in another subject');
select t.denied(format('insert into class_tests (school_id, teacher_id, section_id, subject_id, title, full_marks, held_on) values (%L, %L, %L, %L, '' '', 50, ''2026-12-01'')', :'a', t.u(11), t.u(301), t.u(311)), 'a class test needs a name');
insert into class_tests (id, school_id, teacher_id, section_id, subject_id, exam, full_marks, held_on) values
 (t.u(802), :'a', t.u(11), t.u(301), t.u(311), 'first_terminal', 50, '2026-12-01');
select t.denied(format('insert into class_tests (school_id, teacher_id, section_id, subject_id, exam, full_marks, held_on) values (%L, %L, %L, %L, ''first_terminal'', 50, ''2026-12-01'')', :'a', t.u(11), t.u(301), t.u(311)), 'a class cannot have the same exam twice in a subject');
delete from class_tests where id = t.u(802);
select t.ok((select count(*) from profiles where id in (t.u(16), t.u(17))) = 0, 'teacher cannot browse parents');
select t.login(12);
select t.ok((select count(*) from class_tests) + (select count(*) from test_marks) = 0, 'another teacher cannot see the marks');
select t.login(16);
select t.ok((select count(*) from class_tests) + (select count(*) from test_marks) = 0, 'parent cannot see a draft');
select t.login(13);
select t.ok((select count(*) from class_tests) + (select count(*) from test_marks) = 0, 'student cannot see a draft');
select t.login(11);
update class_tests set published = true where id = t.u(801);
select t.denied('update class_tests set published = false', 'published marks cannot be hidden again');
select t.login(16);
select t.ok((select array_agg(marks) from test_marks) = '{38.5}' and (select count(*) from class_tests) = 1, 'parent sees only their own child''s mark');
select t.ok((select array_agg(id) from profiles where id <> t.u(16)) = array[t.u(13)], 'parent sees only their own child''s name');
select t.ok((select count(*) from enrollments) = 1 and (select count(*) from guardians) = 1, 'parent sees only their own child''s class');
select t.ok((select array_agg(title) from notices) = '{All}', 'parent sees notices for everyone only');
select t.ok((select count(*) from homework) + (select count(*) from submissions) + (select count(*) from questions) + (select count(*) from ready_notes) + (select count(*) from student_records) = 0, 'parent sees no homework, questions, teacher notes or records');
select t.denied('update test_marks set marks = 50', 'parent cannot change a mark');
select t.login(17);
select t.ok((select count(*) from test_marks) = 1 and (select marks is null from test_marks), 'the other parent sees only absent for their child');
select t.login(13);
select t.ok((select array_agg(marks) from test_marks) = '{38.5}', 'student sees only their own mark');
select t.denied('update test_marks set marks = 50', 'student cannot change a mark');
select t.login(24);
select t.ok((select count(*) from test_marks) + (select count(*) from class_tests) + (select count(*) from guardians) = 0, 'parent of another school sees nothing');

-- Subjects of a class
select t.login(10);
insert into grade_subjects (school_id, grade, subject_id, credit_hours) values (:'a', 9, t.u(311), 5), (:'a', 9, t.u(312), 5);
select t.denied(format('insert into grade_subjects (school_id, grade, subject_id, credit_hours) values (%L, 9, %L, 5)', :'a', t.u(411)), 'a subject of another school cannot be used');
select t.denied(format('delete from grade_subjects where subject_id = %L', t.u(311)), 'a subject with marks cannot be removed from the class');
select t.denied(format('delete from subjects where id = %L', t.u(311)), 'a subject with marks cannot be deleted');
delete from grade_subjects where subject_id = t.u(312);
select t.ok((select count(*) from grade_subjects) = 1, 'head removes a subject without marks');
select t.login(11);
select t.ok((select count(*) from grade_subjects) = 1, 'teacher reads the subjects');
select t.denied('update grade_subjects set credit_hours = 1', 'teacher cannot change the subjects');
select t.login(20);
select t.ok((select count(*) from grade_subjects) = 0, 'another school does not see them');

-- Attendance, on the last two days that are not a weekly holiday
reset role;
select max(d)::date as d1, (array_agg(d order by d desc))[2]::date as d2
from generate_series((now() at time zone 'Asia/Kathmandu')::date - 6, (now() at time zone 'Asia/Kathmandu')::date, interval '1 day') d
where extract(isodow from d) not in (6, 7) \gset
select max(d)::date as sat
from generate_series((now() at time zone 'Asia/Kathmandu')::date - 6, (now() at time zone 'Asia/Kathmandu')::date, interval '1 day') d
where extract(isodow from d) = 6 \gset
set role authenticated;
select t.login(11);
insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values
 (:'a', t.u(301), t.u(13), :'d1', 'present', t.u(11)), (:'a', t.u(301), t.u(14), :'d1', 'absent', t.u(11));
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, %L, ''present'', %L)', :'a', t.u(301), t.u(13), :'d1', t.u(11)), 'one entry a day for a student');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, %L, ''present'', %L)', :'a', t.u(301), t.u(13), :'sat', t.u(11)), 'no attendance on a weekly holiday');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, current_date + 3, ''present'', %L)', :'a', t.u(301), t.u(13), t.u(11)), 'no attendance for a future day');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, current_date - 30, ''present'', %L)', :'a', t.u(301), t.u(13), t.u(11)), 'no attendance for a day long ago');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, %L, ''present'', %L)', :'a', t.u(302), t.u(15), :'d1', t.u(11)), 'teacher cannot take attendance of a class they do not teach');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, %L, ''present'', %L)', :'a', t.u(301), t.u(15), :'d1', t.u(11)), 'a student of another class cannot be entered');
select t.denied(format('insert into attendance (school_id, section_id, student_id, day, presence, taken_by) values (%L, %L, %L, %L, ''present'', %L)', :'a', t.u(301), t.u(13), :'d2', t.u(12)), 'nobody takes attendance as someone else');
select t.denied('delete from attendance', 'attendance cannot be deleted');
select t.login(12);
update attendance set presence = 'leave', taken_by = t.u(12) where student_id = t.u(14);
select t.ok((select presence = 'leave' from attendance where student_id = t.u(14)), 'another teacher of the class corrects it');
select t.login(16);
select t.ok((select array_agg(student_id) from attendance) = array[t.u(13)], 'parent sees only their own child''s attendance');
select t.denied('update attendance set presence = ''present''', 'parent cannot change attendance');
select t.login(14);
select t.ok((select array_agg(student_id) from attendance) = array[t.u(14)], 'student sees only their own attendance');
select t.denied(format('update attendance set presence = ''present'', taken_by = %L', t.u(14)), 'student cannot change attendance');
select t.login(10);
select t.ok((select count(*) from attendance) = 2, 'head sees the attendance of the school');
select t.login(20);
select t.ok((select count(*) from attendance) = 0, 'another school does not see it');

select t.login(10);
delete from guardians where parent_id = t.u(17);
select t.login(17);
select t.ok((select count(*) from test_marks) + (select count(*) from class_tests) = 0, 'an unlinked parent loses access at once');

-- Teacher leaves the class: history stays, access ends
select t.login(10);
select t.denied(format('delete from teaching_assignments where teacher_id = %L', t.u(11)), 'assignment with past questions cannot be deleted');
update teaching_assignments set active = false where teacher_id = t.u(11);
select t.login(11);
select t.ok((select count(*) from questions) + (select count(*) from submissions) = 0, 'former teacher loses access');
select t.login(13);
select t.ok((select count(*) from questions) = 1, 'student keeps past questions');
select t.denied(format('insert into questions (school_id, student_id, teacher_id, section_id, subject_id, body) values (%L, %L, %L, %L, %L, ''Hello again'')', :'a', t.u(13), t.u(11), t.u(301), t.u(311)), 'former teacher cannot be asked');

-- Suspended school loses access at once
reset role;
update schools set status = 'suspended' where id = :'a';
set role authenticated;
select t.login(13);
select t.ok((select count(*) from homework) + (select count(*) from submissions) + (select count(*) from questions) + (select count(*) from notices) = 0, 'suspended school loses access');
select t.login(16);
select t.ok((select count(*) from test_marks) + (select count(*) from class_tests) + (select count(*) from guardians) = 0, 'parent of a suspended school loses access');

-- Signed out
reset role; set role anon;
select set_config('request.jwt.claim.sub', '', false);
select t.denied('select * from schools', 'signed-out visitor cannot read schools');
select t.denied('select * from profiles', 'signed-out visitor cannot read profiles');
reset role;
select t.ok((select bool_and(relrowsecurity) from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r'), 'every table has row level security');
\echo
select 'ALL ' || last_value || ' ACCESS CHECKS PASSED' as result from t.passed;
