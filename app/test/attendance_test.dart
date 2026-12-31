import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  // Wednesday 30 December 2026 in Nepal.
  final today = DateTime.utc(2026, 12, 30);
  late MockBackend backend;
  setUp(() => backend = MockBackend(
      latency: Duration.zero, clock: () => DateTime.utc(2026, 12, 30, 5, 30)));

  Future<Session> signIn(AppRole role) {
    final (code, id) = MockBackend.demoLogins[role]!;
    return backend.signIn(schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  Matcher refused(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  Future<void> save(DateTime day, {String section = 's-9a', bool all = true}) async {
    final students = await backend.studentsIn(section);
    await backend.saveAttendance(section, day, {
      for (final st in all ? students : students.skip(1)) st.id: Presence.absent,
    });
  }

  test('attendance needs every student, on a school day of the past week', () async {
    await signIn(AppRole.teacher);
    expect(await backend.attendance('s-9a', today), isEmpty);
    final bad = refused(BackendError.notAllowed);
    await expectLater(save(today, all: false), bad);
    await expectLater(save(today.add(const Duration(days: 1))), bad);
    await expectLater(save(today.subtract(const Duration(days: 8))), bad);
    // Saturday, a weekly holiday.
    await expectLater(save(DateTime.utc(2026, 12, 26)), bad);
    await expectLater(save(today, section: 's-7a'), bad);
    await save(today);
    expect((await backend.attendance('s-9a', today)).values.toSet(), {Presence.absent});
  });

  test('a record is open only to the student, the parent and the office', () async {
    await signIn(AppRole.parent);
    final before = await backend.attendanceOf('student-0904');
    expect(before.percent, inInclusiveRange(75, 100));
    await expectLater(
        backend.attendanceOf('student-0912'), refused(BackendError.notAllowed));
    await expectLater(backend.attendance('s-9a', today), refused(BackendError.notAllowed));
    await signIn(AppRole.teacher);
    await save(today);
    await signIn(AppRole.student);
    final after = await backend.attendanceOf('student-0904');
    expect(after.days.length, before.days.length + 1);
    expect(after.count(Presence.absent), before.count(Presence.absent) + 1);
    await signIn(AppRole.schoolAdmin);
    expect((await backend.attendanceOf('student-0912')).percent, lessThan(75));
    final classes = await backend.schoolAttendance(today);
    expect(classes.where((c) => c.present != null).single.present, 0);
  });

  test('only the office changes subjects, and other schools are not touched', () async {
    const music = SchoolSubject(
        id: '', grade: 9, name: 'Music', nameNe: 'सङ्गीत', creditHours: 2, optional: true);
    for (final role in [AppRole.teacher, AppRole.student, AppRole.parent]) {
      await signIn(role);
      await expectLater(backend.addSubject(music), refused(BackendError.notAllowed));
      await expectLater(
          backend.removeSubject('core-9-Science'), refused(BackendError.notAllowed));
    }
    await signIn(AppRole.schoolAdmin);
    await backend.addSubject(music);
    await expectLater(backend.addSubject(music), refused(BackendError.duplicateSubject));
    await expectLater(
        backend.removeSubject('core-9-Science'), refused(BackendError.hasMarks));
    final list = await backend.subjects(9);
    expect(list.map((s) => s.name), contains('Music'));
    expect((await backend.subjects(8)).map((s) => s.name), isNot(contains('Music')));
    await backend.removeSubject(list.last.id);
    expect(await backend.subjects(9), hasLength(5));

    await backend.addSubject(music);
    await signIn(AppRole.superAdmin);
    final school =
        await backend.approveSchool((await backend.pendingRegistrations()).single.id);
    await backend.signIn(
        schoolCode: school.schoolCode,
        loginId: school.adminLoginId,
        password: MockBackend.demoPassword);
    expect(await backend.subjects(9), hasLength(5));
    expect(await backend.schoolAttendance(today), isEmpty);
  });
}
