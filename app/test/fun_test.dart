import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/general_knowledge.dart';
import 'package:shiksha_setu/data/riddles.dart';
import 'package:shiksha_setu/data/traditional_riddles.dart';
import 'package:shiksha_setu/features/fun/gk_screen.dart';

void main() {
  final nepali = RegExp('[\u0900-\u097F]');

  test('riddles are complete and different from each other', () {
    expect(riddles, hasLength(30));
    expect(riddles.map((r) => r.$1.$1).toSet(), hasLength(30));
    expect(riddles.map((r) => r.$2.$1).toSet(), hasLength(30));
    for (final (riddle, answer) in riddles) {
      for (final (ne, en) in [riddle, answer]) {
        expect(nepali.hasMatch(ne), isTrue, reason: ne);
        expect(nepali.hasMatch(en) || en.isEmpty, isFalse, reason: en);
      }
      expect(riddle.$1.contains(answer.$1), isFalse, reason: answer.$1);
    }
  });

  test('old riddles have an answer and an explanation in both languages', () {
    expect(traditionalRiddles, hasLength(16));
    expect(traditionalRiddles.map((r) => r.$1.$1).toSet(), hasLength(16));
    for (final (riddle, answer, why) in traditionalRiddles) {
      for (final (ne, en) in [riddle, answer, why]) {
        expect(nepali.hasMatch(ne), isTrue, reason: ne);
        expect(nepali.hasMatch(en) || en.isEmpty, isFalse, reason: en);
      }
    }
  });

  test('every question has four different answers and is asked once', () {
    final all = [for (final t in generalKnowledge) ...t.$2];
    expect(all, hasLength(60));
    expect(all.map((q) => q.question.$2).toSet(), hasLength(60));
    for (final t in generalKnowledge) {
      expect(t.$2.length, greaterThanOrEqualTo(quizLength));
    }
    for (final q in all) {
      expect(q.answers.map((a) => a.$1).toSet(), hasLength(4), reason: q.question.$2);
      expect(q.answers.map((a) => a.$2).toSet(), hasLength(4), reason: q.question.$2);
      expect(nepali.hasMatch(q.question.$1) && nepali.hasMatch(q.fact.$1), isTrue);
      for (final en in [q.question.$2, q.fact.$2, ...q.answers.map((a) => a.$2)]) {
        expect(nepali.hasMatch(en) || en.isEmpty, isFalse, reason: en);
      }
    }
  });
}
