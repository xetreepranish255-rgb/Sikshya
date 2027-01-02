# Architecture

## 1. System overview

```mermaid
flowchart LR
  subgraph Phone["Flutter app (Android, iOS)"]
    UI[Screens by role] --> B[Backend interface]
    B --> M[MockBackend: now]
    B --> L[(Local database and outbox: step 5)]
  end
  subgraph Supabase
    A[Auth]
    P[(PostgreSQL with row level security)]
    ST[Private file storage]
    F[Edge Functions]
  end
  L --> A
  L --> P
  L --> ST
  UI --> F
  F --> AI[AI provider]
  F --> N[Firebase push]
  F --> P
```

| Decision | Reason |
|---|---|
| The database decides access, not the app | A changed or copied app still cannot read another school's rows |
| Screens talk only to the `Backend` interface | Mock data is replaced by Supabase without editing screens |
| Dates are stored as Gregorian and shown as Bikram Sambat | Sorting and deadlines stay correct; BS month lengths are data, not a formula |
| No third-party packages in step 1 | Fewer things can break on the first run |
| Accounts, AI and push run in Edge Functions | Secret keys never reach a phone |

## 2. Roles

| | Super administrator | School administrator | Teacher | Student |
|---|---|---|---|---|
| Schools | Approve, reject, suspend | Own school's settings | Read own | Read own |
| Classes, timetable | None | Manage | Read | Read |
| Lesson plans, diary | None | Read | Own | None |
| Homework | None | Read | Own class and subject | Published, own class |
| Submissions | None | Read | Own class and subject | Own |
| Questions | None | Read, handle reports | Own class and subject | Own |
| Dates of birth, consent | None | Manage | None | Own consent |
| Curriculum, national calendar | Manage with a source | Read | Read | Read |

The super administrator deliberately cannot read children's work. 

A parent has the `parent` role and sees only children the school office linked to them (`guardians`), their class,
their published test marks and notices for everyone. Marks (`class_tests`, `test_marks`) belong to the teacher of
the class and subject. A draft is hidden from families, and published marks can be corrected but not hidden again.

## 3. Database

Full definition: `supabase/migrations/`. Main relationships:

```mermaid
erDiagram
  schools ||--o{ memberships : has
  profiles ||--o{ memberships : holds
  schools ||--o{ academic_years : runs
  academic_years ||--o{ sections : contains
  sections ||--o{ enrollments : lists
  sections ||--o{ teaching_assignments : needs
  subjects ||--o{ teaching_assignments : covers
  teaching_assignments ||--o{ timetable_slots : scheduled
  sections ||--o{ lesson_plans : for
  curriculum_units ||--o{ lesson_plans : guides
  sections ||--o{ homework : receives
  homework ||--o{ submissions : collects
  submissions ||--o| submission_reviews : gets
  teaching_assignments ||--o{ questions : answers
  questions ||--o{ question_replies : has
  questions ||--o{ safety_reports : flagged
  memberships ||--o{ guardian_consents : needs
```

How schools are kept apart:

1. Every school-owned row has `school_id`.
2. Composite foreign keys stop a row in one school pointing at a class or person in another.
3. Row level security checks active membership and role on every request. A suspended school loses access at once.
4. Write access is granted column by column. A student cannot mark a question answered, for example.

`supabase/tests/access_test.sql` tries these rules as each role in two schools.

## 4. Folder structure

```text
shiksha_setu/
  .github/workflows/check.yml   compiles, tests, builds the Android test app
  app/
    lib/
      core/       theme, strings (Nepali and English), BS dates, app state
      data/       models, Backend interface, MockBackend
      shared/     widgets used by several features
      features/
        auth/           sign-in
        registration/   school registration
        home/           one home screen per role
        lesson_plans/   step 2
        homework/       step 3
        questions/      step 4
    test/
  supabase/
    migrations/   schema, access rules, calendar data
    tests/        access checks
    functions/    Edge Functions, from step 5
  docs/
```

## 5. Navigation

```mermaid
flowchart TD
  S[Sign in] --> R[Register school] --> W[Wait for approval]
  S --> T[Teacher home]
  S --> U[Student home]
  S --> A[School administrator home]
  S --> X[Super administrator approvals]
  T --> T1[Lesson plan] --> T1a[AI draft, edit, approve]
  T --> T2[Homework] --> T2a[Review and feedback]
  T --> T3[Questions] --> T3a[Reply]
  U --> U1[Homework] --> U1a[Answer, works offline]
  U --> U2[Questions] --> U2a[Ask own subject teacher]
```

## 6. Sign-in

People sign in with school code, ID number and password, because many pupils have no email or phone.
Supabase Auth needs an email or phone, so a server function creates a private internal address for each
school ID and the app never shows it. The school issues a first PIN that must be changed. Repeated wrong
attempts are limited on the server.

## 7. AI

1. The phone sends a unit, class and duration to an Edge Function. It never holds an AI key.
2. The function checks role, school setting, daily limit and, for students, guardian consent.
3. It loads the verified curriculum unit from the database and asks for a fixed JSON structure.
4. No pupil name, ID or school name is sent to the AI provider.
5. The result is saved as a **draft**. A teacher must approve it. Only token counts are logged.

## 8. Protecting children

- Students can write only to teachers assigned to their class and subject. There is no student-to-student chat.
- The school administrator can read every conversation, and both sides are told so.
- Students see their own teachers' names and no classmates.
- Consent is stored separately for the account, AI help and photos, and can be withdrawn.
- Push messages say "New homework", never the content.
- Nepal's Individual Privacy Act 2075 (2018) applies. Ask a Nepali lawyer to review consent wording, how long
  data is kept and where the server is located before launch.

## 9. Offline and slow internet (step 5)

- Text is saved on the phone first. An outbox sends it when a connection returns.
- The phone creates each submission's ID, so a retry cannot make a duplicate. The database enforces this.
- Files show their size before download. Photos are shrunk before upload. Video never plays automatically.

## 10. Calendar and curriculum

- BS month lengths come from `bs_months`. Only 2083 is loaded, checked against a published calendar. For other
  years the app shows the Gregorian date instead of guessing. **Add 2084 before April 2027.**
- Weekly holidays are set per school. In 2083 the federal decision was Saturday and Sunday, but some local
  governments have run Sunday classes, so one national setting would be wrong.
- A national holiday cannot be saved without a source link and a named verifier.
- Curriculum units also need a source. Nepali, English, Mathematics, Science and Social Studies come from
  the 2077 curriculum for Grade 8 (`tools/curriculum/units_2077.txt`) and the 2078 one for Grades 9 and 10
  (`units_2078.txt`). A 2079 edition for Grades 6-8 is listed by the CDC and has not been compared yet.
  Grades 5-7 and the Health subject of Grades 5-8 are in `basic_*.txt`, with an explanation of each topic in our own
  words. Language units of Grades 5-7 have none. The printed hours of three subjects miss the named total; we keep the
  printed rows. **A new Social Studies curriculum (2082) starts in the school year 2084 for Grades 4-12.**
  `tools/curriculum/build.py` rebuilds the app's lists and migrations 0006, 0008-0010, 0019 and 0020 and checks the hours.
  Once they have been applied to a real database, put corrections in a new migration. Suggested weeks are ours.
  Ask the CDC for permission before storing textbook text.

- Teaching notes with answers (`ready_notes`, `teaching_notes`) are readable by teachers only. Ready notes are our
  own text in `tools/curriculum/notes_*.txt`, not official, until a named teacher verifies them. In the
  prototype they are inside the app file, so the screens hide them but a real server is needed to keep them secret.
- Topic explanations (`tools/curriculum/topics_*.txt`, `ready_notes.topics`) follow the order of the unit's topics.
  Figures that change (tax, bills, exchange rates, office holders) are left for the teacher to look up.
- Exam practice (`tools/curriculum/exam_*.txt`, `ready_notes.exam`) is our own wording in the style of the exams, for
  every unit. In Nepali and English a paper is named for a question type, not for a story or poem. A paper is named only if we read it and it asked about that topic.
  Copying real papers needs written permission from the exam board or municipality.
- Test papers and quizzes (`app/lib/data/paper.dart`) are made on the device from exam practice and the notes'
  questions. They are not saved, so there is no table for them yet.
- Notices (`notices`) are written by the school administrator for everyone, teachers or students of that school. The
  database hides each one from people it is not for. They cannot be edited, only deleted. Phone alerts come with push.
- Grades (`app/lib/data/grading.dart`) follow the Letter Grading Directive 2078. GPA is weighted by credit hours, which
  are the official teaching hours divided by 32. There is no GPA while a subject is missing, absent or NG. Theory and
  internal marks are not kept apart yet, so a marksheet is for school exams only and says so.
- Each school chooses the subjects of every class with their credit hours (`grade_subjects`). One with marks cannot be
  removed. An optional subject does not hold back the GPA. Lesson plans and notes exist for the five official ones only.
- Attendance (`attendance`) is one entry for each student and school day. Any teacher of the class takes it, and it can be
  corrected for 7 days. Below 75 percent the app warns, as the Letter Grading Directive asks for 75 before final exams.
- Real accounts use `app/lib/data/supabase_backend.dart`: login and notices so far, and `ConnectedHome` shows only those.
  The login address is `<id>@<school code>.example.com`. Explore as Guest keeps the sample data. The app holds only the
  publishable key. Nobody stays signed in after a reload yet.
- Fun learning (`app/lib/features/fun/`) has riddles and general knowledge for everyone, also in real accounts. The
  content is in the app and was written for it. Most quiz questions are built from fact tables (`gk_*.dart`), so one fact
  is corrected in one place. Scores are not saved.
- Textbooks (`app/lib/data/textbooks.dart`) are links to the Curriculum Development Centre's own files, never copies.
  When a new edition comes out, open the new file, check its class, subject and page count, then change the link.

## 11. Steps

| Step | Contents | Done when |
|---|---|---|
| 1 | Sign-in, registration, home screens | Tests pass and you have tried all four roles |
| 2 | Lesson plans: daily, weekly, annual, practical, on mock AI drafts | A teacher can edit and approve a draft |
| 3 | Homework: create, submit, review, redo | The full loop works between two demo accounts |
| 4 | Questions, replies, reports | A student can reach only assigned teachers |
| 5 | Supabase, offline outbox, real AI, push | Same tests pass against a real project |
| 6 | Pilot in one school | Consent collected, legal review complete |

Later: class setup screens, timetable editor, quizzes, progress reports, video library.
