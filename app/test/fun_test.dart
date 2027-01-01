import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/all_riddles.dart';
import 'package:shiksha_setu/data/general_knowledge.dart';
import 'package:shiksha_setu/data/gk_bank.dart';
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
      expect(nepali.hasMatch(q.question.$1) && nepali.hasMatch(q.fact!.$1), isTrue);
      for (final en in [q.question.$2, q.fact!.$2, ...q.answers.map((a) => a.$2)]) {
        expect(nepali.hasMatch(en) || en.isEmpty, isFalse, reason: en);
      }
    }
  });

  test('there are 500 riddles and none repeats or gives its answer away', () {
    expect(newRiddles.length + traditionalRiddles.length, 500);
    expect(newRiddles.map((r) => r.$1.$1).toSet(), hasLength(newRiddles.length));
    for (final (riddle, answer) in newRiddles) {
      expect(answer.$1.trim(), isNotEmpty);
      expect(riddle.$1.contains(answer.$1), isFalse, reason: riddle.$1);
    }
  });

  test('the quiz has over 1000 sound questions', () {
    final all = [for (final t in gkBank) ...t.$2];
    printOnFailure([for (final t in gkBank) '${t.$1.$2}: ${t.$2.length}'].join(', '));
    expect(all.length, greaterThan(1000));
    for (final t in gkBank.take(4)) {
      expect(t.$2.length, greaterThan(120), reason: t.$1.$2);
    }
    expect(all.map((q) => q.question.$2).toSet(), hasLength(all.length));
    expect(all.map((q) => q.question.$1).toSet(), hasLength(all.length));
    for (final q in all) {
      // Renewable or not has only two answers.
      expect(q.answers.length, anyOf(2, 4), reason: q.question.$2);
      expect(q.answers.map((a) => a.$1).toSet(), hasLength(q.answers.length),
          reason: q.question.$2);
      expect(q.answers.map((a) => a.$2).toSet(), hasLength(q.answers.length),
          reason: q.question.$2);
      for (final text in [q.question.$1, q.question.$2, ...q.answers.map((a) => a.$1)]) {
        expect(text.contains('{') || text.contains('|') || text.trim().isEmpty, isFalse,
            reason: text);
      }
      for (final en in [q.question.$2, ...q.answers.map((a) => a.$2)]) {
        expect(nepali.hasMatch(en), isFalse, reason: en);
      }
      // The answer may not stand in the question, except in names of places,
      // such as Mexico and Mexico City.
      if (gkBank[3].$2.contains(q)) continue;
      expect(q.question.$2.contains(q.right.$2) && q.right.$2.length > 3, isFalse,
          reason: q.question.$2);
    }
  });

  test('the fact tables have the right shape', () {
    Map<String, GkQuestion> by(int topic) =>
        {for (final q in gkBank[topic].$2) q.question.$2: q};
    final world = by(3);
    expect(world['What is the capital of Nepal?']!.right.$2, 'Kathmandu');
    expect(world['Which country has Thimphu as its capital?']!.right.$2, 'Bhutan');
    expect(world['Which continent is Kenya in?']!.right.$2, 'Africa');
    final nepal = gkBank[2].$2;
    expect(nepal.where((q) => q.question.$2.startsWith('Which province is')), hasLength(77));
    expect(by(1)['What is the chemical symbol of iron?']!.right.$2, 'Fe');
    expect(by(0)['What causes cholera?']!.right.$2, 'Bacteria');
  });
}
