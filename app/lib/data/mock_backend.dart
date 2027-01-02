import '../core/bs_date.dart';
import 'backend.dart';
import 'curriculum.dart';
import 'exam_practice.dart';
import 'mock_attendance.dart';
import 'mock_homework.dart';
import 'mock_plans.dart';
import 'mock_questions.dart';
import 'mock_results.dart';
import 'mock_subjects.dart';
import 'models.dart';
import 'ready_notes.dart';
import 'topic_notes.dart';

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
  MockBackend({
    this.latency = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    registrationsSeed.forEach(_addRegistration);
    // Created now, so its due dates count from the day the app was opened.
    _homework = HomeworkStore(today: () => _today, science: _classes);
    _questions = QuestionStore(today: () => _today, science: _classes);
    _attendance = AttendanceStore(today: _today, weeklyHolidays: _holidays);
    _results = ResultStore(today: _today, science: _classes);
    // Oldest first, as they are added.
    for (final (days, audience, title, text) in const [
      (
        6,
        NoticeAudience.everyone,
        'पुस्तकालय बिहान ९ बजेदेखि खुल्छ',
        'अबदेखि पुस्तकालय बिहान ९ बजे खुल्छ। पुस्तक लिन आफ्नो परिचयपत्र ल्याउनुहोस्।'
      ),
      (
        3,
        NoticeAudience.teachers,
        'शिक्षक बैठक',
        'शुक्रबार दिउँसो ३ बजे शिक्षक कोठामा बैठक छ। आफ्नो पाठ योजना साथमा ल्याउनुहोस्।'
      ),
      (
        1,
        NoticeAudience.everyone,
        'Science exhibition / विज्ञान प्रदर्शनी',
        'Classes 8, 9 and 10 can show a project. Tell your science teacher your idea by Friday.\n\n'
            'कक्षा ८, ९ र १० ले परियोजना देखाउन सक्छन्। शुक्रबारसम्म विज्ञान शिक्षकलाई आफ्नो विचार भन्नुहोस्।'
      ),
    ]) {
      _addNotice('school-1', audience, title, text, _today.subtract(Duration(days: days)));
    }
    // Every class except 9 B starts with an approved plan for today.
    for (final (c, topic, part) in [
      (_classes[0], 'g9-science-7', 2),
      (_classes[1], 'g10-science-8', 0),
      (_classes[3], 'g8-science-7', 3),
    ]) {
      _plans.add(_build(PlanRequest(
        taughtClass: c,
        topicId: topic,
        part: part,
        kind: PlanKind.daily,
        startsOn: _today,
        minutes: 45,
        nepali: true,
      ), const {}).copyWith(approved: true));
    }
  }

  static const demoPassword = 'demo1234';
  static const demoSchoolCode = 'NAMUNA01';
  static const platformCode = 'PLATFORM';

  /// Role and login id for the demo buttons on the sign-in screen.
  static const demoLogins = {
    AppRole.teacher: (demoSchoolCode, 'T-014'),
    AppRole.student: (demoSchoolCode, 'S-0904'),
    AppRole.parent: (demoSchoolCode, 'P-0904'),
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

  static const _holidays = {DateTime.saturday, DateTime.sunday};

  /// Classes of the demo teacher that are there from the start.
  static const _classes = [
    TaughtClass(
        sectionId: 's-9a', grade: 9, section: 'A', subject: 'Science', subjectNe: 'विज्ञान'),
    TaughtClass(
        sectionId: 's-10b', grade: 10, section: 'B', subject: 'Science', subjectNe: 'विज्ञान'),
    TaughtClass(
        sectionId: 's-9b', grade: 9, section: 'B', subject: 'Science', subjectNe: 'विज्ञान'),
    TaughtClass(
        sectionId: 's-8a', grade: 8, section: 'A', subject: 'Science', subjectNe: 'विज्ञान'),
  ];

  final Duration latency;
  final DateTime Function() _clock;
  final List<LessonPlan> _plans = [];
  final List<OwnNote> _notes = [];
  final List<SchoolNotice> _notices = [];
  late final HomeworkStore _homework;
  late final QuestionStore _questions;
  late final ResultStore _results;
  late final AttendanceStore _attendance;
  final _subjects = SubjectStore();

  DateTime get _today => dayOf(nepalTime(_clock()));
  final List<_Registration> _pending = [];
  final Set<String> _usedIemis = {'100000001'};
  int _nextId = 1;
  Session? _current;

  final List<_Account> _accounts = [
    _Account(demoSchoolCode, 'T-014', demoPassword,
        _demo('teacher-14', 'Sarita Adhikari', 'सरिता अधिकारी', AppRole.teacher)),
    _Account(demoSchoolCode, 'S-0904', demoPassword,
        _demo('student-0904', 'Aarav Rai', 'आरव राई', AppRole.student)),
    _Account(demoSchoolCode, 'P-0904', demoPassword,
        _demo('parent-0904', 'Dhan Kumari Rai', 'धनकुमारी राई', AppRole.parent)),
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
        weeklyHolidays: _holidays,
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
    final session = _require(AppRole.teacher);
    ClassPeriod science(int start, TaughtClass c, String room) =>
        ClassPeriod(
          startMinute: start,
          endMinute: start + 45,
          subject: c.subject,
          subjectNe: c.subjectNe,
          grade: c.grade,
          section: c.section,
          room: room,
          sectionId: c.sectionId,
          planId: _readyPlan(c.sectionId),
        );
    return TeacherDashboard(
      periods: [
        science(615, _classes[0], '7'),
        science(660, _classes[1], '9'),
        science(765, _classes[2], '8'),
        science(855, _classes[3], '5'),
      ],
      toReview: _homework
          .forTeacher(session.userId)
          .fold(0, (sum, h) => sum + h.waiting),
      openQuestions:
          _questions.visibleTo(session).where((q) => !q.answered).length,
      diaryFilled: false,
      attendanceLeft: _holidays.contains(_today.weekday)
          ? 0
          : _classes.where((c) => _attendance.of(c.sectionId, _today).isEmpty).length,
    );
  }

  @override
  Future<StudentDashboard> studentDashboard() async {
    await _wait();
    final session = _require(AppRole.student);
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
      homework: _homework
          .forStudent(session.userId)
          .where((h) => h.toDo)
          .toList(),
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
    return SchoolDashboard(
      students: 412,
      teachers: 23,
      sections: 14,
      consentMissing: 18,
      unassignedSubjects: 1,
      reports: _questions
          .visibleTo(session)
          .where((q) => q.reportReason != null)
          .length,
    );
  }

  // ---------- Lesson plans ----------

  LessonPlan _build(PlanRequest request, Set<int> holidays) =>
      sampleDraft(request, id: 'plan-${_nextId++}', weeklyHolidays: holidays);

  /// Annual plans are an overview, so they do not count as a plan for today.
  String? _readyPlan(String sectionId) {
    for (final p in _plans.reversed) {
      if (p.approved &&
          p.kind != PlanKind.annual &&
          p.taughtClass.sectionId == sectionId &&
          p.covers(_today)) {
        return p.id;
      }
    }
    return null;
  }

  int _planIndex(String id) {
    final index = _plans.indexWhere((p) => p.id == id);
    if (index < 0) throw const BackendException(BackendError.notFound);
    return index;
  }

  @override
  Future<List<TaughtClass>> taughtClasses() async {
    await _wait();
    _require(AppRole.teacher);
    return _taught;
  }

  @override
  Future<List<CurriculumTopic>> topics(int grade, String subject) async {
    await _wait();
    _require(AppRole.teacher);
    return curriculumFor(grade, subject);
  }

  @override
  Future<List<LessonPlan>> lessonPlans() async {
    await _wait();
    _require(AppRole.teacher);
    return _plans.reversed.toList();
  }

  @override
  Future<LessonPlan> lessonPlan(String id) async {
    await _wait();
    _require(AppRole.teacher);
    return _plans[_planIndex(id)];
  }

  @override
  Future<LessonPlan> draftPlan(PlanRequest request) async {
    await _wait();
    final session = _require(AppRole.teacher);
    // A class without a section is any class of the curriculum, for planning ahead.
    final c = request.taughtClass;
    final allowed = c.section.isEmpty
        ? curriculumFor(c.grade, c.subject).isNotEmpty
        : _classes.any((own) => own.id == c.id);
    if (!allowed) throw const BackendException(BackendError.notAllowed);
    final plan = _build(request, session.weeklyHolidays);
    _plans.add(plan);
    return plan;
  }

  @override
  Future<LessonPlan> savePlan(LessonPlan plan) async {
    await _wait();
    _require(AppRole.teacher);
    return _plans[_planIndex(plan.id)] = plan.copyWith(approved: false);
  }

  @override
  Future<LessonPlan> approvePlan(String id) async {
    await _wait();
    _require(AppRole.teacher);
    final index = _planIndex(id);
    return _plans[index] = _plans[index].copyWith(approved: true);
  }

  @override
  Future<void> deletePlan(String id) async {
    await _wait();
    _require(AppRole.teacher);
    _plans.removeAt(_planIndex(id));
  }

  // ---------- Teaching notes ----------

  int _ownNote(String id, Session session) {
    final index =
        _notes.indexWhere((n) => n.id == id && n.teacherId == session.userId);
    if (index < 0) throw const BackendException(BackendError.notFound);
    return index;
  }

  @override
  Future<UnitNotes> unitNotes(String unitId) async {
    await _wait();
    final session = _require(AppRole.teacher);
    return UnitNotes(
      ready: readyNotes[unitId],
      topics: topicNotes[unitId] ?? const [],
      exam: examPractice[unitId] ?? const [],
      own: _notes
          .where((n) => n.unitId == unitId && n.teacherId == session.userId)
          .toList(),
    );
  }

  @override
  Future<List<BankQuestion>> questionBank(int grade, String subject, {required bool quiz}) async {
    await _wait();
    _require(AppRole.teacher);
    return [
      for (final u in curriculumFor(grade, subject))
        if (quiz)
          for (final q in readyNotes[u.id]?.questions ?? const [])
            BankQuestion(unit: u.number, marks: 1, question: q.question, answer: q.answer)
        else
          for (final q in examPractice[u.id] ?? const <ExamQuestion>[])
            BankQuestion(unit: u.number, marks: q.marks, question: q.question, answer: q.answer),
    ];
  }

  @override
  Future<void> saveNote({
    String? id,
    required String unitId,
    required String question,
    required String text,
  }) async {
    await _wait();
    final session = _require(AppRole.teacher);
    if (text.trim().isEmpty) throw const BackendException(BackendError.notAllowed);
    final note = OwnNote(
      id: id ?? 'note-${_nextId++}',
      teacherId: session.userId,
      unitId: unitId,
      question: question.trim(),
      text: text.trim(),
    );
    if (id == null) {
      _notes.add(note);
    } else {
      _notes[_ownNote(id, session)] = note;
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    await _wait();
    _notes.removeAt(_ownNote(id, _require(AppRole.teacher)));
  }

  // ---------- Notices ----------

  void _addNotice(
          String schoolId, NoticeAudience audience, String title, String text, DateTime day) =>
      _notices.add(SchoolNotice(
        id: 'notice-${_nextId++}',
        schoolId: schoolId,
        audience: audience,
        title: title,
        text: text,
        postedOn: day,
      ));

  @override
  Future<List<SchoolNotice>> notices() async {
    await _wait();
    final session = _current;
    const all = NoticeAudience.everyone;
    final shown = switch (session?.role) {
      AppRole.schoolAdmin => NoticeAudience.values,
      AppRole.teacher => const [all, NoticeAudience.teachers],
      AppRole.student => const [all, NoticeAudience.students],
      AppRole.parent => const [all],
      _ => throw const BackendException(BackendError.notAllowed),
    };
    return [
      for (final n in _notices.reversed)
        if (n.schoolId == session!.schoolId && shown.contains(n.audience)) n,
    ];
  }

  @override
  Future<void> postNotice({
    required NoticeAudience audience,
    required String title,
    required String text,
  }) async {
    await _wait();
    final session = _require(AppRole.schoolAdmin);
    final (t, b) = (title.trim(), text.trim());
    if (t.isEmpty ||
        b.isEmpty ||
        t.length > SchoolNotice.longestTitle ||
        b.length > SchoolNotice.longestText) {
      throw const BackendException(BackendError.notAllowed);
    }
    _addNotice(session.schoolId!, audience, t, b, _today);
  }

  @override
  Future<void> deleteNotice(String id) async {
    await _wait();
    final session = _require(AppRole.schoolAdmin);
    final index = _notices.indexWhere((n) => n.id == id && n.schoolId == session.schoolId);
    if (index < 0) throw const BackendException(BackendError.notFound);
    _notices.removeAt(index);
  }

  // ---------- Subjects ----------

  /// Every class and subject of the signed-in teacher.
  List<TaughtClass> get _taught => [..._classes, ..._subjects.givenTo(_current?.userId ?? '')];

  @override
  Future<List<SchoolSubject>> subjects(int grade) async {
    await _wait();
    final schoolId = _current?.schoolId;
    if (schoolId == null) throw const BackendException(BackendError.notAllowed);
    return _subjects.list(schoolId, grade);
  }

  @override
  Future<void> addSubject(SchoolSubject subject, {String? teacherId}) async {
    await _wait();
    final schoolId = _require(AppRole.schoolAdmin).schoolId!;
    _subjects.add(schoolId, subject, teacherId, [
      if (schoolId == 'school-1')
        for (final c in _classes)
          if (c.grade == subject.grade)
            TaughtClass(
              sectionId: c.sectionId,
              grade: c.grade,
              section: c.section,
              subject: subject.name,
              subjectNe: subject.nameNe,
              optional: subject.optional,
            ),
    ]);
  }

  @override
  Future<void> removeSubject(String id) async {
    await _wait();
    final schoolId = _require(AppRole.schoolAdmin).schoolId!;
    final subject = _subjects.find(schoolId, id);
    if (schoolId == 'school-1' && _results.hasTests(subject.grade, subject.name)) {
      throw const BackendException(BackendError.hasMarks);
    }
    _subjects.remove(schoolId, subject);
  }

  @override
  Future<List<Person>> teachers() async {
    await _wait();
    return _require(AppRole.schoolAdmin).schoolId == 'school-1'
        ? SubjectStore.teachers
        : const [];
  }

  // ---------- Attendance ----------

  @override
  Future<Map<String, Presence>> attendance(String sectionId, DateTime day) async {
    await _wait();
    _teaches(sectionId);
    return _attendance.of(sectionId, dayOf(day));
  }

  @override
  Future<void> saveAttendance(
      String sectionId, DateTime day, Map<String, Presence> entries) async {
    await _wait();
    _teaches(sectionId);
    _attendance.save(sectionId, dayOf(day), entries, today: _today, weeklyHolidays: _holidays);
  }

  @override
  Future<AttendanceRecord> attendanceOf(String studentId) async {
    await _wait();
    _mayRead(studentId);
    return _attendance.record(studentId);
  }

  @override
  Future<List<SectionAttendance>> schoolAttendance(DateTime day) async {
    await _wait();
    if (_require(AppRole.schoolAdmin).schoolId != 'school-1') return const [];
    return [
      for (final id in AttendanceStore.sections)
        if ((ResultStore.classOf(id), _attendance.of(id, dayOf(day))) case (final c, final entries))
          SectionAttendance(
            grade: c.$1,
            section: c.$2,
            students: ResultStore.studentsIn(id).length,
            present: entries.isEmpty
                ? null
                : entries.values.where((p) => p == Presence.present).length,
          ),
    ]..sort((a, b) =>
        a.grade != b.grade ? a.grade.compareTo(b.grade) : a.section.compareTo(b.section));
  }

  // ---------- Tests and results ----------

  void _teaches(String sectionId, [String? subject]) {
    _require(AppRole.teacher);
    final teaches = _taught
        .any((c) => c.sectionId == sectionId && (subject == null || c.subject == subject));
    if (!teaches) throw const BackendException(BackendError.notAllowed);
  }

  @override
  Future<List<Person>> studentsIn(String sectionId) async {
    await _wait();
    _teaches(sectionId);
    return ResultStore.studentsIn(sectionId);
  }

  @override
  Future<List<ClassTest>> classTests() async {
    await _wait();
    return _results.forTeacher(_require(AppRole.teacher).userId);
  }

  @override
  Future<void> saveTest({
    String? id,
    required TaughtClass taughtClass,
    required ExamKind exam,
    required String title,
    required int fullMarks,
    required DateTime heldOn,
    required Map<String, double?> marks,
    required bool publish,
  }) async {
    await _wait();
    _teaches(taughtClass.sectionId, taughtClass.subject);
    _results.save(ClassTest(
      id: id ?? '',
      teacherId: _require(AppRole.teacher).userId,
      taughtClass: taughtClass,
      exam: exam,
      title: title.trim(),
      fullMarks: fullMarks,
      heldOn: heldOn,
      published: publish,
      marks: marks,
    ));
  }

  @override
  Future<void> deleteTest(String id) async {
    await _wait();
    _results.delete(id, _require(AppRole.teacher).userId);
  }

  @override
  Future<List<Learner>> myChildren() async {
    await _wait();
    return _results.childrenOf(_require(AppRole.parent).userId);
  }

  @override
  Future<List<Learner>> schoolStudents() async {
    await _wait();
    return _require(AppRole.schoolAdmin).schoolId == 'school-1'
        ? ResultStore.everyStudent()
        : const [];
  }

  /// A student's own record is open to them, their parent and the school office.
  void _mayRead(String studentId) {
    final session = _current;
    final allowed = switch (session?.role) {
      AppRole.student => session!.userId == studentId,
      AppRole.parent => _results.childrenOf(session!.userId).any((c) => c.id == studentId),
      AppRole.schoolAdmin => session!.schoolId == 'school-1',
      _ => false,
    };
    if (!allowed) throw const BackendException(BackendError.notAllowed);
  }

  @override
  Future<List<TestResult>> results(String studentId) async {
    await _wait();
    _mayRead(studentId);
    return _results.resultsOf(studentId);
  }

  // ---------- Homework ----------

  @override
  Future<List<HomeworkProgress>> homeworkList() async {
    await _wait();
    return _homework.forTeacher(_require(AppRole.teacher).userId);
  }

  @override
  Future<HomeworkProgress> homeworkProgress(String id) async {
    await _wait();
    return _homework.progress(id, _require(AppRole.teacher).userId);
  }

  @override
  Future<Homework> createHomework({
    required TaughtClass taughtClass,
    required String title,
    required String instructions,
    required DateTime dueOn,
  }) async {
    await _wait();
    final session = _require(AppRole.teacher);
    _teaches(taughtClass.sectionId, taughtClass.subject);
    return _homework.add(Homework(
      id: 'homework-${_nextId++}',
      teacherId: session.userId,
      taughtClass: taughtClass,
      title: title,
      instructions: instructions,
      dueOn: dayOf(dueOn),
    ));
  }

  @override
  Future<void> deleteHomework(String id) async {
    await _wait();
    _homework.delete(id, _require(AppRole.teacher).userId);
  }

  @override
  Future<void> reviewSubmission(String id, ReviewResult result, String feedback) async {
    await _wait();
    _homework.review(id, _require(AppRole.teacher).userId, result, feedback);
  }

  @override
  Future<List<StudentHomework>> myHomework() async {
    await _wait();
    return _homework.forStudent(_require(AppRole.student).userId);
  }

  @override
  Future<void> saveAnswer(String homeworkId, String answer, {required bool submit}) async {
    await _wait();
    _homework.answer(homeworkId, _require(AppRole.student), answer, submit: submit);
  }

  // ---------- Questions ----------

  Session _signedIn() {
    final session = _current;
    if (session == null) throw const BackendException(BackendError.notAllowed);
    return session;
  }

  @override
  Future<List<SubjectTeacher>> myTeachers() async {
    await _wait();
    return _questions.teachersOf(_require(AppRole.student).userId);
  }

  @override
  Future<List<Question>> questions() async {
    await _wait();
    return _questions.visibleTo(_signedIn());
  }

  @override
  Future<Question> question(String id) async {
    await _wait();
    return _questions.open(id, _signedIn());
  }

  @override
  Future<void> askQuestion(SubjectTeacher teacher, String text) async {
    await _wait();
    _questions.ask(_require(AppRole.student), teacher, text,
        id: 'question-${_nextId++}');
  }

  @override
  Future<void> replyToQuestion(String id, String text) async {
    await _wait();
    _questions.reply(id, _signedIn(), text);
  }

  @override
  Future<void> reportQuestion(String id, String reason) async {
    await _wait();
    _questions.report(id, _signedIn(), reason);
  }

  @override
  Future<void> closeReport(String id) async {
    await _wait();
    _questions.closeReport(id, _require(AppRole.schoolAdmin));
  }
}
