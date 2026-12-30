import 'models.dart';

enum BackendError { wrongDetails, duplicateSchool, notAllowed, notFound, offline }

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

  Future<List<TaughtClass>> taughtClasses();
  Future<List<CurriculumTopic>> topics(TaughtClass taughtClass);
  Future<List<LessonPlan>> lessonPlans();
  Future<LessonPlan> lessonPlan(String id);

  /// Creates and stores a draft. A draft is never shown as ready.
  Future<LessonPlan> draftPlan(PlanRequest request);

  /// Any change turns an approved plan back into a draft.
  Future<LessonPlan> savePlan(LessonPlan plan);
  Future<LessonPlan> approvePlan(String id);
  Future<void> deletePlan(String id);
}
