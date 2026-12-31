import 'curriculum.dart';
import 'models.dart';

/// Nepal's Letter Grading Directive, 2078, the same for classes 1 to 12.
enum Grade {
  aPlus('A+', 90, 4.0),
  a('A', 80, 3.6),
  bPlus('B+', 70, 3.2),
  b('B', 60, 2.8),
  cPlus('C+', 50, 2.4),
  c('C', 40, 2.0),
  d('D', 35, 1.6),
  notGraded('NG', 0, null);

  const Grade(this.letter, this.from, this.point);

  final String letter;

  /// Lowest percent for this grade.
  final int from;

  /// Null below 35 percent, where the directive gives no grade point.
  final double? point;

  static Grade of(double marks, int fullMarks) {
    // Whole tenths of a mark, so 89.9 percent never rounds up to 90.
    final tenths = (marks * 10).round();
    return values.firstWhere((g) => tenths * 10 >= g.from * fullMarks);
  }
}

/// Percent with one digit after the point, cut and not rounded up.
double percentOf(double marks, int fullMarks) =>
    ((marks * 10).round() * 100 ~/ fullMarks) / 10;

/// One credit hour is 32 hours of teaching. The hours are the official ones.
int creditHours(int grade, String subject) =>
    curriculumFor(grade, subject).fold(0, (sum, u) => sum + u.hours) ~/ 32;

/// Everything one student got in one school exam.
class Marksheet {
  Marksheet(this.exam, Iterable<TestResult> all)
      : results = [
          for (final (_, subject) in curriculumSubjects)
            for (final r in all)
              if (r.exam == exam && r.subject == subject) r,
        ];

  final ExamKind exam;

  /// In the order of [curriculumSubjects].
  final List<TestResult> results;

  /// Subjects whose marks are not published yet, as (Nepali, English).
  List<(String, String)> get missing => [
        for (final s in curriculumSubjects)
          if (!results.any((r) => r.subject == s.$2)) s,
      ];

  /// Grade points weighted by credit hours. Null while a subject is missing,
  /// and when the student was absent or not graded in any subject.
  double? get gpa {
    if (missing.isNotEmpty) return null;
    var points = 0.0;
    var hours = 0;
    for (final r in results) {
      final point = r.grade?.point;
      if (point == null) return null;
      final credit = creditHours(r.classGrade, r.subject);
      points += point * credit;
      hours += credit;
    }
    return hours == 0 ? null : points / hours;
  }

  /// One for every school exam with a published mark, newest exam first.
  static List<Marksheet> from(List<TestResult> results) => [
        for (final exam in ExamKind.values.reversed)
          if (exam != ExamKind.classTest && results.any((r) => r.exam == exam))
            Marksheet(exam, results),
      ];
}
