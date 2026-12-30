import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  var today = DateTime.utc(2026, 12, 30);
  late MockBackend backend;

  Future<void> signIn(AppRole role) async {
    final (code, id) = MockBackend.demoLogins[role]!;
    await backend.signIn(
        schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  Matcher failsWith(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  Future<StudentHomework> mine(String id) async =>
      (await backend.myHomework()).singleWhere((h) => h.homework.id == id);

  setUp(() {
    today = DateTime.utc(2026, 12, 30);
    backend = MockBackend(latency: Duration.zero, clock: () => today);
  });

  test('a teacher sees only homework they set', () async {
    await signIn(AppRole.teacher);
    final list = await backend.homeworkList();
    expect(list.map((p) => p.homework.id), isNot(contains('maths')));
    await expectLater(
        backend.homeworkProgress('maths'), failsWith(BackendError.notFound));
  });

  test('a student sees homework for their own class only', () async {
    await signIn(AppRole.student);
    final list = await backend.myHomework();
    expect(list.map((h) => h.homework.id), ['first-law', 'inertia', 'maths']);
  });

  test('an unfinished answer stays private until it is handed in', () async {
    await signIn(AppRole.student);
    await backend.saveAnswer('inertia', 'half', submit: false);
    expect((await mine('inertia')).toDo, isTrue);

    await signIn(AppRole.teacher);
    var p = await backend.homeworkProgress('inertia');
    expect(p.submissions.map((s) => s.answer), isNot(contains('half')));
    expect(p.missing.map((m) => m.$1), contains('Aarav Rai'));

    await signIn(AppRole.student);
    await backend.saveAnswer('inertia', 'whole', submit: true);
    await signIn(AppRole.teacher);
    p = await backend.homeworkProgress('inertia');
    expect(p.submissions.map((s) => s.answer), contains('whole'));
    expect(p.missing.map((m) => m.$1), isNot(contains('Aarav Rai')));
  });

  test('redo reopens the work and it comes back for checking', () async {
    await signIn(AppRole.student);
    await backend.saveAnswer('inertia', 'first try', submit: true);
    final id = (await mine('inertia')).submission!.id;

    await signIn(AppRole.teacher);
    final before = (await backend.teacherDashboard()).toReview;
    await backend.reviewSubmission(id, ReviewResult.redo, 'Add two more');
    expect((await backend.teacherDashboard()).toReview, before - 1);

    await signIn(AppRole.student);
    final again = await mine('inertia');
    expect(again.toDo, isTrue);
    expect(again.submission!.feedback, 'Add two more');
    await backend.saveAnswer('inertia', 'second try', submit: true);

    await signIn(AppRole.teacher);
    expect((await backend.teacherDashboard()).toReview, before);
    await backend.reviewSubmission(id, ReviewResult.understood, '');

    await signIn(AppRole.student);
    expect((await mine('inertia')).submission!.finished, isTrue);
    await expectLater(backend.saveAnswer('inertia', 'changed', submit: true),
        failsWith(BackendError.notAllowed));
  });

  test('redo without feedback and empty answers are refused', () async {
    await signIn(AppRole.student);
    await expectLater(backend.saveAnswer('inertia', '  ', submit: true),
        failsWith(BackendError.notAllowed));
    await signIn(AppRole.teacher);
    await expectLater(
        backend.reviewSubmission('inertia/student-0901', ReviewResult.redo, ' '),
        failsWith(BackendError.notAllowed));
  });

  test('homework with student work cannot be deleted', () async {
    await signIn(AppRole.teacher);
    await expectLater(
        backend.deleteHomework('inertia'), failsWith(BackendError.hasSubmissions));
    final c = (await backend.taughtClasses()).first;
    final h = await backend.createHomework(
        taughtClass: c, title: 'New', instructions: 'Do it', dueOn: today);
    await backend.deleteHomework(h.id);
    expect((await backend.homeworkList()).map((p) => p.homework.id),
        isNot(contains(h.id)));
  });

  test('work handed in after the due date is marked late', () async {
    await signIn(AppRole.student);
    today = DateTime.utc(2027, 1, 1); // due 31 December
    await backend.saveAnswer('inertia', 'late', submit: true);
    final h = await mine('inertia');
    expect(h.submission!.isLate(h.homework), isTrue);
  });

  test('roles cannot use each other\'s homework actions', () async {
    await signIn(AppRole.student);
    await expectLater(backend.homeworkList(), failsWith(BackendError.notAllowed));
    await expectLater(
        backend.reviewSubmission('inertia/student-0901', ReviewResult.understood, ''),
        failsWith(BackendError.notAllowed));
    await signIn(AppRole.teacher);
    await expectLater(backend.myHomework(), failsWith(BackendError.notAllowed));
  });
}
