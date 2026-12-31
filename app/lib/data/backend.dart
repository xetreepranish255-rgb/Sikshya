import 'models.dart';

enum BackendError { wrongDetails, duplicateSchool, duplicateExam, duplicateSubject, hasMarks, notAllowed, notFound, hasSubmissions, phoneNumber, offline }

class BackendException implements Exception {
  const BackendException(this.error);

  final BackendError error;

  @override
  String toString() => 'BackendException(${error.name})';
}

/// Everything the screens may ask for. The prototype uses MockBackend; a
/// SupabaseBackend with the same methods replaces it without touching a screen.
///
/// Methods take no role or user id. The backend works out who is asking from the
/// signed-in session, exactly as the database does.
abstract interface class Backend {
  Future<Session> signIn({
    required String schoolCode,
    required String loginId,
    required String password,
  });
  Future<void> signOut();

  Future<void> registerSchool(RegistrationDraft draft);
  Future<List<PendingRegistration>> pendingRegistrations();
  Future<ApprovedSchool> approveSchool(String registrationId);
  Future<void> rejectSchool(String registrationId, String reason);

  Future<TeacherDashboard> teacherDashboard();
  Future<StudentDashboard> studentDashboard();
  Future<SchoolDashboard> schoolDashboard();

  /// Notices for the signed-in person, newest first. The school administrator
  /// sees them all, and is the only one who may post or delete.
  Future<List<SchoolNotice>> notices();
  Future<void> postNotice({
    required NoticeAudience audience,
    required String title,
    required String text,
  });
  Future<void> deleteNotice(String id);

  // Subjects of the signed-in person's school, one class at a time.
  Future<List<SchoolSubject>> subjects(int grade);

  /// For the school administrator. The teacher gets it in every section.
  Future<void> addSubject(SchoolSubject subject, {String? teacherId});

  /// Refused once a student has a mark in it.
  Future<void> removeSubject(String id);
  Future<List<Person>> teachers();

  // Attendance. Any teacher of the class takes it, once a day for the class.
  /// By student id, and empty when it has not been taken.
  Future<Map<String, Presence>> attendance(String sectionId, DateTime day);

  /// Needs every student of the class, on a school day of the past week.
  Future<void> saveAttendance(
      String sectionId, DateTime day, Map<String, Presence> entries);

  /// Open to the same people as [results].
  Future<AttendanceRecord> attendanceOf(String studentId);

  /// Every class on one day, for the school administrator.
  Future<List<SectionAttendance>> schoolAttendance(DateTime day);

  Future<List<TaughtClass>> taughtClasses();
  Future<List<CurriculumTopic>> topics(int grade, String subject);
  Future<List<LessonPlan>> lessonPlans();
  Future<LessonPlan> lessonPlan(String id);

  /// Creates and stores a draft. A draft is never shown as ready.
  Future<LessonPlan> draftPlan(PlanRequest request);

  /// Any change turns an approved plan back into a draft.
  Future<LessonPlan> savePlan(LessonPlan plan);
  Future<LessonPlan> approvePlan(String id);
  Future<void> deletePlan(String id);

  // Teaching notes with answers. Teachers only: everyone else is refused, and
  // nobody sees what another teacher wrote.
  Future<UnitNotes> unitNotes(String unitId);

  /// Questions with answers for a paper. A [quiz] has short ones, one mark each.
  Future<List<BankQuestion>> questionBank(int grade, String subject, {required bool quiz});

  /// Adds a note, or changes the one with [id].
  Future<void> saveNote({
    String? id,
    required String unitId,
    required String question,
    required String text,
  });
  Future<void> deleteNote(String id);

  // Tests and marks, for the teacher of the class.
  Future<List<Person>> studentsIn(String sectionId);
  Future<List<ClassTest>> classTests();

  /// Adds a test, or changes the one with [id]. A published test needs a mark or
  /// "absent" (null) for every student, and cannot be hidden again. A class has
  /// each school exam once in a subject.
  Future<void> saveTest({
    String? id,
    required TaughtClass taughtClass,
    required ExamKind exam,
    required String title,
    required int fullMarks,
    required DateTime heldOn,
    required Map<String, double?> marks,
    required bool publish,
  });
  Future<void> deleteTest(String id);

  /// The children the school has linked to the signed-in parent.
  Future<List<Learner>> myChildren();

  /// Every student of the school, for the school administrator.
  Future<List<Learner>> schoolStudents();

  /// Published results of one student, for the student themselves, their parent
  /// or the school administrator.
  Future<List<TestResult>> results(String studentId);

  // Homework, for the teacher who set it.
  Future<List<HomeworkProgress>> homeworkList();
  Future<HomeworkProgress> homeworkProgress(String id);
  Future<Homework> createHomework({
    required TaughtClass taughtClass,
    required String title,
    required String instructions,
    required DateTime dueOn,
  });

  /// Refused once a student has started, so no work is lost.
  Future<void> deleteHomework(String id);
  Future<void> reviewSubmission(String id, ReviewResult result, String feedback);

  // Homework, for the signed-in student.
  Future<List<StudentHomework>> myHomework();
  Future<void> saveAnswer(String homeworkId, String answer, {required bool submit});

  // Questions. A student sees their own, a teacher those sent to them, and the
  // school administrator every conversation in the school, to read only.
  Future<List<SubjectTeacher>> myTeachers();
  Future<List<Question>> questions();
  Future<Question> question(String id);

  /// Both refuse a message that holds a mobile number.
  Future<void> askQuestion(SubjectTeacher teacher, String text);
  Future<void> replyToQuestion(String id, String text);

  /// Goes to the school administrator. The other person is not told.
  Future<void> reportQuestion(String id, String reason);
  Future<void> closeReport(String id);
}
