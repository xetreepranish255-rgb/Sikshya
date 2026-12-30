import 'backend.dart';
import 'models.dart';

class _Account {
  const _Account(this.schoolCode, this.loginId, this.password, this.session);

  final String schoolCode;
  final String loginId;
  final String password;
  final Session session;
}

class _Registration {
  const _Registration(this.view, this.draft);

  final PendingRegistration view;
  final RegistrationDraft draft;
}

/// In-memory data for the prototype. Everything resets when the app restarts.
/// All people, schools and codes are invented.
class MockBackend implements Backend {
  MockBackend({this.latency = const Duration(milliseconds: 400)}) {
    registrationsSeed.forEach(_addRegistration);
  }

  static const demoPassword = 'demo1234';
  static const demoSchoolCode = 'NAMUNA01';
  static const platformCode = 'PLATFORM';

  /// Role and login id for the demo buttons on the sign-in screen.
  static const demoLogins = {
    AppRole.teacher: (demoSchoolCode, 'T-014'),
    AppRole.student: (demoSchoolCode, 'S-0904'),
    AppRole.schoolAdmin: (demoSchoolCode, 'ADMIN-1'),
    AppRole.superAdmin: (platformCode, 'SUPER-1'),
  };

  static const registrationsSeed = [
    RegistrationDraft(
      kind: SchoolKind.private,
      nameEn: 'Udaharan Academy',
      nameNe: 'उदाहरण एकेडेमी',
      iemisCode: '200000002',
      province: 'Koshi',
      district: 'Ilam',
      municipality: 'Ilam Municipality',
      ward: 2,
      headName: 'Sample Principal',
      phone: '9800000002',
      password: demoPassword,
    ),
  ];

  final Duration latency;
  final List<_Registration> _pending = [];
  final Set<String> _usedIemis = {'100000001'};
  int _nextId = 1;
  Session? _current;

  final List<_Account> _accounts = [
    _Account(demoSchoolCode, 'T-014', demoPassword,
        _demo('teacher-14', 'Sarita Adhikari', 'सरिता अधिकारी', AppRole.teacher)),
    _Account(demoSchoolCode, 'S-0904', demoPassword,
        _demo('student-0904', 'Aarav Rai', 'आरव राई', AppRole.student)),
    _Account(demoSchoolCode, 'ADMIN-1', demoPassword,
        _demo('admin-1', 'Hari Prasad Dahal', 'हरि प्रसाद दाहाल', AppRole.schoolAdmin)),
    const _Account(
      platformCode,
      'SUPER-1',
      demoPassword,
      Session(
        userId: 'super-1',
        name: 'Platform Team',
        nameNe: 'प्लेटफर्म टोली',
        role: AppRole.superAdmin,
      ),
    ),
  ];

  static Session _demo(String id, String name, String nameNe, AppRole role) =>
      Session(
        userId: id,
        name: name,
        nameNe: nameNe,
        role: role,
        schoolId: 'school-1',
        schoolName: 'Namuna Secondary School',
        schoolNameNe: 'नमुना माध्यमिक विद्यालय',
        weeklyHolidays: const {DateTime.saturday, DateTime.sunday},
      );

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  Session _require(AppRole role) {
    final session = _current;
    if (session == null || session.role != role) {
      throw const BackendException(BackendError.notAllowed);
    }
    return session;
  }

  void _addRegistration(RegistrationDraft d) {
    _usedIemis.add(d.iemisCode);
    _pending.add(_Registration(
      PendingRegistration(
        id: 'registration-${_nextId++}',
        kind: d.kind,
        nameEn: d.nameEn,
        nameNe: d.nameNe,
        iemisCode: d.iemisCode,
        place: '${d.municipality} ${d.ward}, ${d.district}, ${d.province}',
        headName: d.headName,
        phone: d.phone,
      ),
      d,
    ));
  }

  @override
  Future<Session> signIn({
    required String schoolCode,
    required String loginId,
    required String password,
  }) async {
    await _wait();
    final code = schoolCode.trim().toUpperCase();
    final id = loginId.trim().toUpperCase();
    for (final a in _accounts) {
      if (a.schoolCode == code && a.loginId == id && a.password == password) {
        return _current = a.session;
      }
    }
    // One message for every cause, so nobody can probe which IDs exist.
    throw const BackendException(BackendError.wrongDetails);
  }

  @override
  Future<void> signOut() async => _current = null;

  @override
  Future<void> registerSchool(RegistrationDraft draft) async {
    await _wait();
    if (_usedIemis.contains(draft.iemisCode)) {
      throw const BackendException(BackendError.duplicateSchool);
    }
    _addRegistration(draft);
  }

  @override
  Future<List<PendingRegistration>> pendingRegistrations() async {
    await _wait();
    _require(AppRole.superAdmin);
    return [for (final r in _pending) r.view];
  }

  _Registration _take(String id) {
    final index = _pending.indexWhere((r) => r.view.id == id);
    if (index < 0) throw const BackendException(BackendError.notFound);
    return _pending.removeAt(index);
  }

  @override
  Future<ApprovedSchool> approveSchool(String registrationId) async {
    await _wait();
    _require(AppRole.superAdmin);
    final d = _take(registrationId).draft;
    final letters = d.nameEn.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
    final stem = letters.length > 6 ? letters.substring(0, 6) : letters.padRight(4, 'X');
    final number = _nextId++;
    final code = '$stem${number.toString().padLeft(2, '0')}';
    _accounts.add(_Account(
      code,
      'ADMIN-1',
      d.password,
      Session(
        userId: 'admin-$code',
        name: d.headName,
        nameNe: d.headName,
        role: AppRole.schoolAdmin,
        schoolId: 'school-$code',
        schoolName: d.nameEn,
        schoolNameNe: d.nameNe,
      ),
    ));
    return ApprovedSchool(schoolCode: code, adminLoginId: 'ADMIN-1');
  }

  @override
  Future<void> rejectSchool(String registrationId, String reason) async {
    await _wait();
    _require(AppRole.superAdmin);
    final rejected = _take(registrationId);
    // The school may correct its details and apply again.
    _usedIemis.remove(rejected.draft.iemisCode);
  }

  @override
  Future<TeacherDashboard> teacherDashboard() async {
    await _wait();
    _require(AppRole.teacher);
    ClassPeriod science(int start, int grade, String section, String room, bool plan) =>
        ClassPeriod(
          startMinute: start,
          endMinute: start + 45,
          subject: 'Science',
          subjectNe: 'विज्ञान',
          grade: grade,
          section: section,
          room: room,
          hasPlan: plan,
        );
    return TeacherDashboard(
      periods: [
        science(615, 9, 'A', '7', true),
        science(660, 10, 'B', '9', false),
        science(765, 9, 'B', '8', true),
        science(855, 8, 'A', '5', true),
      ],
      toReview: 12,
      openQuestions: 3,
      diaryFilled: false,
    );
  }

  @override
  Future<StudentDashboard> studentDashboard() async {
    await _wait();
    _require(AppRole.student);
    ClassPeriod period(int start, String subject, String subjectNe) => ClassPeriod(
          startMinute: start,
          endMinute: start + 45,
          subject: subject,
          subjectNe: subjectNe,
          grade: 9,
          section: 'A',
          room: '7',
        );
    return StudentDashboard(
      periods: [
        period(615, 'Science', 'विज्ञान'),
        period(660, 'English', 'अंग्रेजी'),
        period(705, 'Mathematics', 'गणित'),
        period(765, 'Nepali', 'नेपाली'),
        period(810, 'Social Studies', 'सामाजिक अध्ययन'),
      ],
      homework: const [
        HomeworkSummary(
          title: 'Three examples of inertia',
          titleNe: 'जडत्वका तीन उदाहरण',
          subject: 'Science',
          subjectNe: 'विज्ञान',
          dueInDays: 1,
        ),
        HomeworkSummary(
          title: 'Exercise 5.2, questions 1 to 6',
          titleNe: 'अभ्यास ५.२, प्रश्न १ देखि ६',
          subject: 'Mathematics',
          subjectNe: 'गणित',
          dueInDays: 3,
        ),
      ],
      resources: const [
        LearningResource(
          title: 'Force and motion: notes',
          titleNe: 'बल र चाल: नोट',
          subject: 'Science',
          subjectNe: 'विज्ञान',
          sizeMb: 1,
        ),
        LearningResource(
          title: 'Syringe experiment: video',
          titleNe: 'सिरिन्जको प्रयोग: भिडियो',
          subject: 'Science',
          subjectNe: 'विज्ञान',
          sizeMb: 6,
        ),
      ],
    );
  }

  @override
  Future<SchoolDashboard> schoolDashboard() async {
    await _wait();
    final session = _require(AppRole.schoolAdmin);
    // A newly approved school starts empty and never sees another school's data.
    if (session.schoolId != 'school-1') {
      return const SchoolDashboard(
        students: 0,
        teachers: 0,
        sections: 0,
        consentMissing: 0,
        unassignedSubjects: 0,
      );
    }
    return const SchoolDashboard(
      students: 412,
      teachers: 23,
      sections: 14,
      consentMissing: 18,
      unassignedSubjects: 1,
    );
  }
}
