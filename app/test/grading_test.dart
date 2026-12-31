import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/curriculum.dart';
import 'package:shiksha_setu/data/grading.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  TestResult result(String subject, double? marks, {int full = 100, int grade = 9}) => TestResult(
        exam: ExamKind.firstTerminal,
        title: '',
        subject: subject,
        subjectNe: subject,
        classGrade: grade,
        section: 'A',
        heldOn: DateTime.utc(2026, 12, 1),
        fullMarks: full,
        marks: marks,
      );
  Marksheet sheet(List<double?> marks, {int grade = 9}) => Marksheet(ExamKind.firstTerminal, [
        for (final (i, m) in marks.indexed) result(curriculumSubjects[i].$2, m, grade: grade),
      ]);

  test('grades change exactly at the limits of the directive', () {
    const limits = {
      100.0: 'A+', 90.0: 'A+', 89.9: 'A', 80.0: 'A', 79.9: 'B+', 70.0: 'B+', 69.9: 'B', //
      60.0: 'B', 59.9: 'C+', 50.0: 'C+', 49.9: 'C', 40.0: 'C', 39.9: 'D', 35.0: 'D', //
      34.9: 'NG', 0.0: 'NG',
    };
    limits.forEach((marks, letter) => expect(Grade.of(marks, 100).letter, letter, reason: '$marks'));
    expect(Grade.of(17.5, 50).letter, 'D');
    expect(Grade.of(17.4, 50).letter, 'NG');
    expect(Grade.of(26.9, 30).letter, 'A');
    expect(percentOf(26.9, 30), 89.6);
    expect(percentOf(50, 50), 100);
  });

  test('credit hours follow the official hours', () {
    for (final (_, subject) in curriculumSubjects) {
      expect(creditHours(8, subject), 5);
      for (final grade in [9, 10]) {
        expect(creditHours(grade, subject), subject == 'Social Studies' ? 4 : 5);
      }
    }
  });

  test('GPA is weighted by credit hours', () {
    // Science A+, Maths A, Social C, Nepali B, English B+.
    final gpa = sheet([95, 85, 45, 65, 75]).gpa!;
    expect(gpa, closeTo((4.0 * 5 + 3.6 * 5 + 2.0 * 4 + 2.8 * 5 + 3.2 * 5) / 24, 1e-9));
    expect(sheet([95, 95, 95, 95, 95]).gpa, closeTo(4, 1e-9));
  });

  test('no GPA when a subject is missing, absent or not graded', () {
    expect(sheet([95, 85, 45, 65]).gpa, isNull);
    expect(sheet([95, 85, 45, 65]).missing.single.$2, 'English');
    expect(sheet([95, 85, 45, 65, null]).gpa, isNull);
    expect(sheet([95, 85, 45, 65, 34.9]).gpa, isNull);
  });
}
