# Shiksha Setu (शिक्षा सेतु)

A learning app for community and private schools in Nepal. This is **step 4** of the MVP: sign-in,
school registration and approval, a home screen for each role, lesson planning, homework with feedback, and supervised questions, on mock data.
Lesson planning uses the official units and teaching hours: Grade 5 (2078 curriculum), Grades 6 to 8 (2077), Grades 9 and 10 (2078).
Teachers also get short notes with questions and answers for every unit.

- Design, database and roadmap: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Mobile app: `app/` (pictures in `app/assets` are cut from the owner's own design)
- Database and access rules: `supabase/`

## Run the app on a computer

You need [Flutter](https://docs.flutter.dev/get-started/install) stable, 3.24 or newer. Run `flutter doctor` first.

```bash
cd app
flutter create . --project-name shiksha_setu --org np.shikshasetu --platforms=android,ios,web
flutter pub get
flutter test
flutter run            # phone or emulator; add "-d chrome" to use a browser
```

`flutter create` adds the Android and iOS project folders. It does not replace existing files.
Building for iPhone needs a Mac with Xcode.

## Try it without a computer

1. Create a **private** GitHub repository and upload the contents of this folder, including `.github`.
2. Open **Actions > check**. It compiles the app, runs every test and builds an Android test app.
3. Download `shiksha-setu-android-test` from the finished run and install the APK inside it.

## Demo accounts

**Explore as Guest** on the first screen opens these. Every password is `demo1234`.

| Role | School code | ID number |
|---|---|---|
| Teacher | NAMUNA01 | T-014 |
| Student | NAMUNA01 | S-0904 |
| School administrator | NAMUNA01 | ADMIN-1 |
| Super administrator | PLATFORM | SUPER-1 |

Try this: register a new school, sign in as super administrator, approve it, then sign in with the new
school code, `ADMIN-1` and the password you chose. The new school starts empty. Mock data resets when
the app restarts.

## Run the database checks

Needs a local Postgres 15 or newer. It creates and deletes its own test database.

```bash
PGHOST=localhost PGUSER=postgres bash supabase/tests/run.sh
```

## Before any real pupil data

This prototype must not hold real information. It stores mock passwords in memory and has no server.
