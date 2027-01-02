import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';
import 'package:shiksha_setu/data/official_units.dart';

/// Classes 8-10 in the five main subjects have notes with answers and exam practice.
bool _hasReadyNotes(String unitId) => !RegExp('^g[567]-|^g8-health').hasMatch(unitId);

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
        if (!_hasReadyNotes(u.id)) continue;
        final ready = (await backend.unitNotes(u.id)).ready;
        expect(ready, isNotNull, reason: u.id);
        expect(ready!.points.length, greaterThanOrEqualTo(2), reason: u.id);
        expect(ready.questions.length, greaterThanOrEqualTo(2), reason: u.id);
        count++;
      }
    }
    expect(count, 216);
  });

  test('every topic of every unit has an explanation', () async {
    var count = 0;
    for (final units in officialUnits.values) {
      for (final u in units) {
        // Language units of Classes 5-7 are taught from the textbook and have none.
        if (RegExp('^g[567]-(nepali|english)').hasMatch(u.id)) continue;
        final topics = (await backend.unitNotes(u.id)).topics;
        expect(topics.length, u.parts.length, reason: u.id);
        expect(topics.every((t) => t.explain.$1.length > 40 && t.explain.$2.length > 40), isTrue,
            reason: u.id);
        count += topics.length;
      }
    }
    expect(count, 830 + 452);
  });

  test('every unit of every subject has exam practice', () async {
    var count = 0;
    for (final MapEntry(:key, value: units) in officialUnits.entries) {
      for (final u in units) {
        if (!_hasReadyNotes(u.id)) continue;
        final exam = (await backend.unitNotes(u.id)).exam;
        expect(exam, isNotEmpty, reason: u.id);
        count += exam.length;
        // Class 9 has no national exam, so no paper may be named there.
        if (key.$1 == 9) expect(exam.every((q) => q.papers.isEmpty), isTrue, reason: u.id);
      }
    }
    expect(count, greaterThan(380));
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
