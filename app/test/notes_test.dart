import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';
import 'package:shiksha_setu/data/official_units.dart';

void main() {
  late MockBackend backend;
  const unit = 'g9-science-7';

  Future<void> signIn(AppRole role) {
    final (code, id) = MockBackend.demoLogins[role]!;
    return backend.signIn(
        schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  setUp(() async {
    backend = MockBackend(latency: Duration.zero);
    await signIn(AppRole.teacher);
  });

  Matcher failsWith(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  test('every unit of every subject has notes, questions and answers', () async {
    var count = 0;
    for (final units in officialUnits.values) {
      for (final u in units) {
        final ready = (await backend.unitNotes(u.id)).ready;
        expect(ready, isNotNull, reason: u.id);
        expect(ready!.points.length, greaterThanOrEqualTo(2), reason: u.id);
        expect(ready.questions.length, greaterThanOrEqualTo(2), reason: u.id);
        count++;
      }
    }
    expect(count, 216);
  });

  test('science, maths and social studies have exam practice for every unit', () async {
    var count = 0;
    for (final MapEntry(:key, value: units) in officialUnits.entries) {
      final expected = !['English', 'Nepali'].contains(key.$2);
      for (final u in units) {
        final exam = (await backend.unitNotes(u.id)).exam;
        expect(exam.isNotEmpty, expected, reason: u.id);
        count += exam.length;
        // Class 9 has no national exam, so no paper may be named there.
        if (key.$1 == 9) expect(exam.every((q) => q.papers.isEmpty), isTrue, reason: u.id);
      }
    }
    expect(count, greaterThan(180));
  });

  test('only teachers can read or write notes', () async {
    for (final role in [AppRole.student, AppRole.schoolAdmin, AppRole.superAdmin]) {
      await signIn(role);
      expect(backend.unitNotes(unit), failsWith(BackendError.notAllowed));
      expect(backend.saveNote(unitId: unit, question: '', text: 'x'),
          failsWith(BackendError.notAllowed));
      expect(backend.deleteNote('note-1'), failsWith(BackendError.notAllowed));
    }
    await backend.signOut();
    expect(backend.unitNotes(unit), failsWith(BackendError.notAllowed));
  });

  test('a teacher adds, changes and deletes their own note', () async {
    await backend.saveNote(unitId: unit, question: 'Q', text: ' A ');
    var own = (await backend.unitNotes(unit)).own;
    expect(own.single.text, 'A');
    expect((await backend.unitNotes('g9-science-8')).own, isEmpty);
    await backend.saveNote(id: own.single.id, unitId: unit, question: 'Q', text: 'B');
    own = (await backend.unitNotes(unit)).own;
    expect(own.single.text, 'B');
    await expectLater(backend.saveNote(unitId: unit, question: '', text: '  '),
        failsWith(BackendError.notAllowed));
    await backend.deleteNote(own.single.id);
    expect((await backend.unitNotes(unit)).own, isEmpty);
    await expectLater(backend.deleteNote(own.single.id), failsWith(BackendError.notFound));
  });
}
