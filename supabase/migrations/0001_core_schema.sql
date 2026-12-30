-- Shiksha Setu core schema.
-- Every school-owned row carries school_id. Composite foreign keys (school_id, id)
-- make it impossible to link rows that belong to two different schools.
-- Dates are stored in the Gregorian calendar; Bikram Sambat is a display concern.

create schema if not exists private;
revoke all on schema private from public;

create type public.app_role as enum ('school_admin', 'teacher', 'student');
create type public.school_kind as enum ('community', 'private');
create type public.school_status as enum ('active', 'suspended');
create type public.registration_status as enum ('pending', 'approved', 'rejected');
create type public.member_status as enum ('invited', 'active', 'disabled');
create type public.plan_kind as enum ('daily', 'weekly', 'annual', 'practical');
create type public.plan_status as enum ('draft', 'approved');
create type public.homework_status as enum ('draft', 'published', 'closed');
create type public.submission_status as enum ('draft', 'submitted');
create type public.review_result as enum ('understood', 'needs_improvement', 'redo');
create type public.question_status as enum ('open', 'answered');
create type public.event_kind as enum ('holiday', 'exam', 'school_event', 'notice');
create type public.consent_kind as enum ('account', 'ai_assistance', 'photo_upload');

-- ---------- People and schools ----------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (length(trim(full_name)) between 2 and 120),
  full_name_ne text,
  language text not null default 'ne' check (language in ('ne', 'en')),
  created_at timestamptz not null default now()
);

create table public.platform_admins (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.schools (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-Z0-9]{4,12}$'),
  name_en text not null,
  name_ne text not null,
  kind public.school_kind not null,
  iemis_code text not null unique,
  province text not null,
  district text not null,
  municipality text not null,
  ward smallint not null check (ward between 1 and 40),
  status public.school_status not null default 'active',
  -- ISO weekday numbers, 1 = Monday ... 7 = Sunday. Differs by local government.
  weekly_holidays smallint[] not null default '{6}'
    check (weekly_holidays <@ array[1,2,3,4,5,6,7]::smallint[]),
  student_ai_enabled boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.school_registrations (
  id uuid primary key default gen_random_uuid(),
  applicant_id uuid not null references public.profiles (id) on delete cascade,
  name_en text not null check (length(trim(name_en)) >= 3),
  name_ne text not null check (length(trim(name_ne)) >= 3),
  kind public.school_kind not null,
  iemis_code text not null check (iemis_code ~ '^[0-9]{6,12}$'),
  province text not null,
  district text not null,
  municipality text not null,
  ward smallint not null check (ward between 1 and 40),
  contact_phone text not null check (contact_phone ~ '^[0-9]{7,10}$'),
  status public.registration_status not null default 'pending',
  decision_note text,
  decided_by uuid references public.profiles (id),
  decided_at timestamptz,
  school_id uuid references public.schools (id),
  created_at timestamptz not null default now()
);
create unique index one_pending_registration_per_code
  on public.school_registrations (iemis_code) where status = 'pending';
create index on public.school_registrations (applicant_id);

create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role public.app_role not null,
  status public.member_status not null default 'active',
  login_id text not null,
  created_at timestamptz not null default now(),
  unique (school_id, user_id, role),
  unique (school_id, role, login_id)
);
create index on public.memberships (user_id);

-- Kept apart from profiles so teachers never receive it by accident.
create table public.student_records (
  school_id uuid not null,
  student_id uuid not null,
  role public.app_role not null default 'student' check (role = 'student'),
  admission_no text,
  date_of_birth date,
  primary key (school_id, student_id),
  foreign key (school_id, student_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);

create table public.guardian_consents (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  role public.app_role not null default 'student' check (role = 'student'),
  kind public.consent_kind not null,
  guardian_name text not null,
  guardian_relation text not null,
  granted_at timestamptz not null default now(),
  revoked_at timestamptz,
  recorded_by uuid not null references public.profiles (id),
  foreign key (school_id, student_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create unique index one_live_consent
  on public.guardian_consents (school_id, student_id, kind) where revoked_at is null;

-- ---------- Classes ----------

create table public.academic_years (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  bs_year smallint not null check (bs_year between 2070 and 2150),
  starts_on date not null,
  ends_on date not null check (ends_on > starts_on),
  is_current boolean not null default false,
  unique (school_id, id),
  unique (school_id, bs_year)
);
create unique index one_current_year on public.academic_years (school_id) where is_current;

create table public.sections (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  grade smallint not null check (grade between 0 and 12),
  name text not null,
  unique (school_id, id),
  unique (academic_year_id, grade, name),
  foreign key (school_id, academic_year_id)
    references public.academic_years (school_id, id) on delete cascade
);

create table public.subjects (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  name_en text not null,
  name_ne text not null,
  is_active boolean not null default true,
  unique (school_id, id),
  unique (school_id, name_en)
);

create table public.enrollments (
  school_id uuid not null,
  section_id uuid not null,
  student_id uuid not null,
  role public.app_role not null default 'student' check (role = 'student'),
  roll_no smallint,
  primary key (section_id, student_id),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, student_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create index on public.enrollments (student_id);

create table public.teaching_assignments (
  school_id uuid not null,
  section_id uuid not null,
  subject_id uuid not null,
  teacher_id uuid not null,
  role public.app_role not null default 'teacher' check (role = 'teacher'),
  -- Set to false when a teacher changes class, so past questions are kept.
  active boolean not null default true,
  primary key (section_id, subject_id, teacher_id),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade,
  foreign key (school_id, teacher_id, role)
    references public.memberships (school_id, user_id, role) on delete cascade
);
create index on public.teaching_assignments (teacher_id);

create table public.timetable_slots (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools (id) on delete cascade,
  section_id uuid not null,
  subject_id uuid not null,
  teacher_id uuid not null,
  weekday smallint not null check (weekday between 1 and 7),
  period_no smallint not null check (period_no between 1 and 12),
  starts_at time not null,
  ends_at time not null check (ends_at > starts_at),
  room text,
  unique (section_id, weekday, period_no),
  unique (teacher_id, weekday, period_no),
  foreign key (section_id, subject_id, teacher_id)
    references public.teaching_assignments (section_id, subject_id, teacher_id) on delete cascade,
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade
);

-- ---------- Curriculum and calendar (national reference data) ----------

create table public.curriculum_units (
  id uuid primary key default gen_random_uuid(),
  grade smallint not null check (grade between 0 and 12),
  subject_name_en text not null,
  unit_no smallint not null,
  title_en text not null,
  title_ne text not null,
  outcomes jsonb not null default '[]',
  teaching_hours smallint,
  edition_bs smallint not null,
  source_url text not null,
  verified_by uuid references public.profiles (id),
  verified_at timestamptz,
  unique (grade, subject_name_en, edition_bs, unit_no)
);

create table public.bs_months (
  bs_year smallint not null,
  bs_month smallint not null check (bs_month between 1 and 12),
  starts_on date not null unique,
  days smallint not null check (days between 29 and 32),
  source_url text not null,
  primary key (bs_year, bs_month)
);

create table public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  school_id uuid references public.schools (id) on delete cascade,
  kind public.event_kind not null,
  title_en text not null,
  title_ne text not null,
  body text,
  starts_on date not null,
  ends_on date not null check (ends_on >= starts_on),
  source_url text,
  verified_by uuid references public.profiles (id),
  verified_at timestamptz,
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  -- A national entry cannot exist without a source and a named verifier.
  constraint national_events_are_verified check (
    school_id is not null
    or (source_url is not null and verified_by is not null and verified_at is not null)
  )
);
create index on public.calendar_events (school_id, starts_on);

-- ---------- Teaching ----------

create table public.lesson_plans (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  teacher_id uuid not null references public.profiles (id),
  section_id uuid not null,
  subject_id uuid not null,
  curriculum_unit_id uuid references public.curriculum_units (id),
  kind public.plan_kind not null default 'daily',
  title text not null,
  starts_on date not null,
  ends_on date not null check (ends_on >= starts_on),
  content jsonb not null default '{}',
  ai_generated boolean not null default false,
  status public.plan_status not null default 'draft',
  approved_at timestamptz,
  updated_at timestamptz not null default now(),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade
);
create index on public.lesson_plans (teacher_id, starts_on);
create index on public.lesson_plans (school_id);

create table public.teaching_diary (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  teacher_id uuid not null references public.profiles (id),
  section_id uuid not null,
  subject_id uuid not null,
  lesson_plan_id uuid references public.lesson_plans (id) on delete set null,
  taught_on date not null,
  covered text not null,
  reflection text,
  unique (teacher_id, section_id, subject_id, taught_on),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade
);

create table public.homework (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  teacher_id uuid not null references public.profiles (id),
  section_id uuid not null,
  subject_id uuid not null,
  title text not null check (length(trim(title)) >= 3),
  instructions text not null,
  due_at timestamptz not null,
  status public.homework_status not null default 'draft',
  created_at timestamptz not null default now(),
  unique (school_id, id),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade,
  foreign key (school_id, subject_id) references public.subjects (school_id, id) on delete cascade
);
create index on public.homework (section_id, due_at);

create table public.submissions (
  -- The phone creates this id, so a retry after a lost connection cannot duplicate work.
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  homework_id uuid not null,
  student_id uuid not null references public.profiles (id) on delete cascade,
  answer text not null default '',
  attachment_paths text[] not null default '{}',
  status public.submission_status not null default 'draft',
  submitted_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (school_id, id),
  unique (homework_id, student_id),
  foreign key (school_id, homework_id) references public.homework (school_id, id) on delete cascade
);
create index on public.submissions (student_id);

create table public.submission_reviews (
  submission_id uuid primary key,
  school_id uuid not null,
  teacher_id uuid not null references public.profiles (id),
  result public.review_result not null,
  feedback text not null default '',
  reviewed_at timestamptz not null default now(),
  foreign key (school_id, submission_id) references public.submissions (school_id, id) on delete cascade
);

-- ---------- Supervised questions ----------

create table public.questions (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null references public.profiles (id) on delete cascade,
  teacher_id uuid not null references public.profiles (id),
  section_id uuid not null,
  subject_id uuid not null,
  body text not null check (length(trim(body)) between 5 and 2000),
  status public.question_status not null default 'open',
  created_at timestamptz not null default now(),
  unique (school_id, id),
  -- Only a teacher assigned to this class and subject can be asked.
  foreign key (section_id, subject_id, teacher_id)
    references public.teaching_assignments (section_id, subject_id, teacher_id),
  foreign key (school_id, section_id) references public.sections (school_id, id) on delete cascade
);
create index on public.questions (teacher_id, status);
create index on public.questions (student_id);

create table public.question_replies (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  question_id uuid not null,
  author_id uuid not null references public.profiles (id),
  body text not null check (length(trim(body)) between 1 and 4000),
  created_at timestamptz not null default now(),
  foreign key (school_id, question_id) references public.questions (school_id, id) on delete cascade
);
create index on public.question_replies (question_id, created_at);

create table public.safety_reports (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null,
  question_id uuid not null,
  reporter_id uuid not null references public.profiles (id),
  reason text not null,
  resolved_by uuid references public.profiles (id),
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key (school_id, question_id) references public.questions (school_id, id) on delete cascade
);

-- ---------- AI usage and devices ----------

-- Written only by the server. Holds counts, never prompts or a child's words.
create table public.ai_usage (
  id bigint generated always as identity primary key,
  school_id uuid not null references public.schools (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  feature text not null,
  input_tokens integer not null default 0,
  output_tokens integer not null default 0,
  created_at timestamptz not null default now()
);
create index on public.ai_usage (school_id, created_at);

create table public.device_tokens (
  token text primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  platform text not null check (platform in ('android', 'ios')),
  updated_at timestamptz not null default now()
);
