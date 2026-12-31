import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/curriculum.dart';
import 'package:shiksha_setu/data/exam_practice.dart';
import 'package:shiksha_setu/data/models.dart';
import 'package:shiksha_setu/data/paper.dart';

void main() {
  List<BankQuestion> bank(int grade, String subject) => [
        for (final u in curriculumFor(grade, subject))
          for (final q in examPractice[u.id]!)
            BankQuestion(unit: u.number, marks: q.marks, question: q.question, answer: q.answer),
      ];

  /// The best total up to [target] that these questions can make.
  int best(List<BankQuestion> bank, int target) {
    var totals = {0};
    for (final q in bank) {
      totals = {...totals, for (final t in totals) if (t + q.marks <= target) t + q.marks};
    }
    return totals.reduce(max);
  }

  test('a paper is as close to the marks asked for as it can be, without repeats', () {
    for (final grade in curriculumGrades) {
      for (final (_, subject) in curriculumSubjects) {
        final all = bank(grade, subject);
        for (final target in [10, 20, 30, 50, 75]) {
          for (var seed = 0; seed < 5; seed++) {
            final paper = makePaper(all, target, Random(seed));
            final reason = '$grade $subject $target';
            expect(totalMarks(paper), best(all, target), reason: reason);
            expect(paper.toSet().length, paper.length, reason: reason);
          }
        }
      }
    }
  });

  test('a paper covers many units, not one', () {
    for (var seed = 0; seed < 20; seed++) {
      final paper = makePaper(bank(10, 'English'), 30, Random(seed));
      expect(paper.map((q) => q.unit).toSet().length, paper.length);
    }
  });

  test('a swap keeps the marks and never repeats a question', () {
    final all = bank(9, 'Science');
    final paper = makePaper(all, 20, Random(1));
    for (final q in paper) {
      for (final other in swapsFor(q, paper, all)) {
        expect(other.marks, q.marks);
        expect(paper.contains(other), isFalse);
      }
    }
  });
}
