import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

Matcher failsWith(BackendError error) =>
    throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

const draft = RegistrationDraft(
  kind: SchoolKind.community,
  nameEn: 'Test School',
  nameNe: 'परीक्षण विद्यालय',
  iemisCode: '300000003',
  province: 'Koshi',
  district: 'Jhapa',
  municipality: 'Shivasatakshi',
  ward: 5,
  headName: 'Test Head',
  phone: '9800000003',
  password: 'long-enough',
);

void main() {
  late MockBackend backend;
  setUp(() => backend = MockBackend(latency: Duration.zero));

  Future<Session> demo(AppRole role) {
    final (code, id) = MockBackend.demoLogins[role]!;
    return backend.signIn(
        schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  test('each demo account signs in with its own role', () async {
    for (final role in AppRole.values) {
      expect((await demo(role)).role, role);
    }
  });

  test('wrong password and unknown ID give the same answer', () {
    expect(backend.signIn(schoolCode: 'NAMUNA01', loginId: 'T-014', password: 'x'),
        failsWith(BackendError.wrongDetails));
    expect(backend.signIn(schoolCode: 'NAMUNA01', loginId: 'NOBODY', password: 'x'),
        failsWith(BackendError.wrongDetails));
  });

  test('a role cannot open another role\'s data', () async {
    await demo(AppRole.student);
    expect(backend.teacherDashboard(), failsWith(BackendError.notAllowed));
    expect(backend.schoolDashboard(), failsWith(BackendError.notAllowed));
    expect(backend.pendingRegistrations(), failsWith(BackendError.notAllowed));
  });

  test('nothing is available after signing out', () async {
    await demo(AppRole.teacher);
    await backend.signOut();
    expect(backend.teacherDashboard(), failsWith(BackendError.notAllowed));
  });

  test('a school registers, is approved, signs in and starts empty', () async {
    await backend.registerSchool(draft);
    await expectLater(
        backend.registerSchool(draft), failsWith(BackendError.duplicateSchool));

    await demo(AppRole.superAdmin);
    final waiting = await backend.pendingRegistrations();
    final mine = waiting.singleWhere((r) => r.iemisCode == draft.iemisCode);
    final school = await backend.approveSchool(mine.id);
    expect(school.schoolCode, matches(RegExp(r'^[A-Z0-9]{4,12}$')));

    final head = await backend.signIn(
        schoolCode: school.schoolCode,
        loginId: school.adminLoginId,
        password: draft.password);
    expect(head.role, AppRole.schoolAdmin);
    expect((await backend.schoolDashboard()).students, 0);
  });

  test('a rejected school can correct its details and apply again', () async {
    await backend.registerSchool(draft);
    await demo(AppRole.superAdmin);
    final mine = (await backend.pendingRegistrations())
        .singleWhere((r) => r.iemisCode == draft.iemisCode);
    await backend.rejectSchool(mine.id, 'Wrong ward');
    await backend.registerSchool(draft);
  });
}
