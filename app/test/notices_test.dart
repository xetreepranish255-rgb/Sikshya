import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  late MockBackend backend;
  setUp(() => backend = MockBackend(latency: Duration.zero));

  Future<void> signIn(AppRole role) async {
    final (code, id) = MockBackend.demoLogins[role]!;
    await backend.signIn(schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  Matcher refused(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  Future<Set<String>> titles(AppRole role) async {
    await signIn(role);
    return (await backend.notices()).map((n) => n.title).toSet();
  }

  test('each notice reaches only the people it is for', () async {
    await signIn(AppRole.schoolAdmin);
    for (final a in NoticeAudience.values) {
      await backend.postNotice(audience: a, title: ' ${a.name} ', text: 'x');
    }
    expect((await backend.notices()).first.title, 'students');
    expect(await titles(AppRole.schoolAdmin), containsAll(['everyone', 'teachers', 'students']));
    final teacher = await titles(AppRole.teacher);
    expect(teacher, containsAll(['everyone', 'teachers']));
    expect(teacher, isNot(contains('students')));
    final student = await titles(AppRole.student);
    expect(student, containsAll(['everyone', 'students']));
    expect(student, isNot(contains('teachers')));
  });

  test('only the school administrator writes and deletes', () async {
    await signIn(AppRole.teacher);
    final id = (await backend.notices()).first.id;
    for (final role in [AppRole.teacher, AppRole.student, AppRole.superAdmin]) {
      await signIn(role);
      await expectLater(
          backend.postNotice(audience: NoticeAudience.everyone, title: 'x', text: 'x'),
          refused(BackendError.notAllowed));
      await expectLater(backend.deleteNotice(id), refused(BackendError.notAllowed));
    }
    await expectLater(backend.notices(), refused(BackendError.notAllowed));
    await signIn(AppRole.schoolAdmin);
    await expectLater(
        backend.postNotice(audience: NoticeAudience.everyone, title: ' ', text: 'x'),
        refused(BackendError.notAllowed));
    await backend.deleteNotice(id);
    await expectLater(backend.deleteNotice(id), refused(BackendError.notFound));
  });

  test('another school sees none of them and cannot delete them', () async {
    await signIn(AppRole.schoolAdmin);
    final id = (await backend.notices()).first.id;
    await signIn(AppRole.superAdmin);
    final waiting = (await backend.pendingRegistrations()).single;
    final school = await backend.approveSchool(waiting.id);
    await backend.signIn(
        schoolCode: school.schoolCode,
        loginId: school.adminLoginId,
        password: MockBackend.demoPassword);
    expect(await backend.notices(), isEmpty);
    await expectLater(backend.deleteNotice(id), refused(BackendError.notFound));
  });
}
