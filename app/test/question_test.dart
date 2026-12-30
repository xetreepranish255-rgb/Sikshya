import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/core/bs_date.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  late MockBackend backend;

  Future<void> signIn(AppRole role) async {
    final (code, id) = MockBackend.demoLogins[role]!;
    await backend.signIn(
        schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  Matcher failsWith(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  Future<Set<String>> ids() async => {for (final q in await backend.questions()) q.id};

  setUp(() => backend = MockBackend(latency: Duration.zero));

  test('each role sees only the conversations it should', () async {
    await signIn(AppRole.student);
    expect(await ids(), {'mass', 'triangle'});
    await expectLater(backend.question('bus'), failsWith(BackendError.notFound));

    await signIn(AppRole.teacher);
    expect(await ids(), {'mass', 'bus', 'work', 'water'});
    await expectLater(backend.question('triangle'), failsWith(BackendError.notFound));

    await signIn(AppRole.schoolAdmin);
    expect(await ids(), hasLength(5));

    await signIn(AppRole.superAdmin);
    expect(await ids(), isEmpty);
  });

  test('a student can ask only a teacher of their own class and subject', () async {
    await signIn(AppRole.student);
    final teachers = await backend.myTeachers();
    expect(teachers.map((t) => t.name), ['Sarita Adhikari', 'Ramesh Khanal']);
    final stranger = SubjectTeacher(
        teacherId: 'teacher-99',
        name: 'Other',
        nameNe: 'अन्य',
        taughtClass: teachers.first.taughtClass);
    await expectLater(backend.askQuestion(stranger, 'Hello there'),
        failsWith(BackendError.notAllowed));
  });

  test('a reply answers the question and a follow-up opens it again', () async {
    await signIn(AppRole.teacher);
    final before = (await backend.teacherDashboard()).openQuestions;
    expect(before, 3);
    await signIn(AppRole.student);
    await backend.replyToQuestion('mass', 'One more thing');
    await signIn(AppRole.teacher);
    expect((await backend.teacherDashboard()).openQuestions, 4);
    await backend.replyToQuestion('mass', 'Of course');
    expect((await backend.question('mass')).answered, isTrue);
    expect((await backend.teacherDashboard()).openQuestions, 3);
  });

  test('mobile numbers are refused in both scripts, other numbers are fine', () async {
    for (final text in ['9812345678', '98 1234-5678', '९८१२३४५६७८', '९७ ४१२३ ४५६७']) {
      expect(hasMobileNumber(text), isTrue, reason: text);
    }
    for (final text in ['299792458 m/s', '9.8 m/s²', '2083-09-16', '1000000000']) {
      expect(hasMobileNumber(text), isFalse, reason: text);
    }
    await signIn(AppRole.teacher);
    await expectLater(backend.replyToQuestion('bus', 'Call 9812345678'),
        failsWith(BackendError.phoneNumber));
  });

  test('only the school administrator sees a report, and can close it', () async {
    await signIn(AppRole.student);
    await backend.reportQuestion('mass', 'Please look');
    expect((await backend.question('mass')).reportReason, isNull);
    await signIn(AppRole.teacher);
    expect((await backend.question('mass')).reportReason, isNull);
    await expectLater(backend.closeReport('mass'), failsWith(BackendError.notAllowed));

    await signIn(AppRole.schoolAdmin);
    expect((await backend.schoolDashboard()).reports, 1);
    expect((await backend.question('mass')).reportReason, 'Please look');
    await backend.closeReport('mass');
    expect((await backend.schoolDashboard()).reports, 0);
  });

  test('the school administrator reads but never writes', () async {
    await signIn(AppRole.schoolAdmin);
    await expectLater(
        backend.replyToQuestion('bus', 'Hi'), failsWith(BackendError.notAllowed));
  });
}
