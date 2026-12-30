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
}
