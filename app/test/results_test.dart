import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  late MockBackend backend;
  setUp(() => backend = MockBackend(latency: Duration.zero));

  Future<Session> signIn(AppRole role) {
    final (code, id) = MockBackend.demoLogins[role]!;
    return backend.signIn(schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  Matcher refused(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  Future<void> save(Map<String, double?> marks,
      {String? id, bool publish = true, ExamKind exam = ExamKind.classTest}) async {
    final class9a = (await backend.taughtClasses()).firstWhere((c) => c.sectionId == 's-9a');
    await backend.saveTest(
      id: id,
      taughtClass: class9a,
      exam: exam,
      title: 'New test',
      fullMarks: 20,
      heldOn: DateTime.utc(2026, 12, 30),
      marks: marks,
      publish: publish,
    );
  }

  const full = {
    'student-0904': 19.0,
    'student-0901': 10.0,
    'student-0912': null,
    'student-0915': 0.0,
    'student-0921': 12.5,
  };

  test('a parent sees their own children and nobody else', () async {
    await signIn(AppRole.parent);
    final children = await backend.myChildren();
    expect(children.map((c) => (c.id, c.grade, c.section)),
        [('student-0904', 9, 'A'), ('student-0815', 8, 'A')]);
    for (final c in children) {
      expect(await backend.results(c.id), isNotEmpty);
    }
    await expectLater(backend.results('student-0901'), refused(BackendError.notAllowed));
    await expectLater(backend.classTests(), refused(BackendError.notAllowed));
    await expectLater(backend.studentsIn('s-9a'), refused(BackendError.notAllowed));
  });

  test('a student sees only their own results', () async {
    await signIn(AppRole.student);
    expect(await backend.results('student-0904'), hasLength(5));
    await expectLater(backend.results('student-0815'), refused(BackendError.notAllowed));
    await expectLater(backend.myChildren(), refused(BackendError.notAllowed));
  });

  test('families see marks only after they are published', () async {
    Future<Iterable<String>> seen() async {
      await signIn(AppRole.parent);
      return (await backend.results('student-0904')).map((r) => r.title);
    }

    await signIn(AppRole.teacher);
    await save(full, publish: false);
    expect(await seen(), isNot(contains('New test')));
    await signIn(AppRole.teacher);
    final draft = (await backend.classTests()).firstWhere((t) => t.title == 'New test');
    await save(full, id: draft.id);
    expect(await seen(), contains('New test'));
    await signIn(AppRole.teacher);
    await backend.deleteTest(draft.id);
    expect(await seen(), isNot(contains('New test')));
  });

  test('wrong marks are refused', () async {
    await signIn(AppRole.teacher);
    await expectLater(save({...full, 'student-0904': 21}), refused(BackendError.notAllowed));
    await expectLater(save({...full, 'student-0904': -1}), refused(BackendError.notAllowed));
    await expectLater(save({...full, 'student-0802': 5}), refused(BackendError.notAllowed));
    await expectLater(save({'student-0904': 5}), refused(BackendError.notAllowed));
    await save({'student-0904': 5}, publish: false);
  });

  test('a class has each school exam once in a subject', () async {
    await signIn(AppRole.teacher);
    await expectLater(
        save(full, exam: ExamKind.firstTerminal), refused(BackendError.duplicateExam));
    await save(full, exam: ExamKind.secondTerminal);
  });

  test('the school office reaches every student of its own school only', () async {
    await signIn(AppRole.schoolAdmin);
    final students = await backend.schoolStudents();
    expect(students, hasLength(12));
    expect(await backend.results('student-0901'), isNotEmpty);
    await signIn(AppRole.superAdmin);
    await expectLater(backend.results('student-0901'), refused(BackendError.notAllowed));
    final school =
        await backend.approveSchool((await backend.pendingRegistrations()).single.id);
    await backend.signIn(
        schoolCode: school.schoolCode,
        loginId: school.adminLoginId,
        password: MockBackend.demoPassword);
    expect(await backend.schoolStudents(), isEmpty);
    await expectLater(backend.results('student-0901'), refused(BackendError.notAllowed));
  });

  test('a parent gets notices for everyone, not for teachers', () async {
    await signIn(AppRole.parent);
    final notices = await backend.notices();
    expect(notices, isNotEmpty);
    expect(notices.every((n) => n.audience == NoticeAudience.everyone), isTrue);
  });
}
