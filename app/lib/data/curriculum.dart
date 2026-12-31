import 'models.dart';
import 'official_units.dart';

/// Subjects with official units, in the order the app shows them.
const curriculumSubjects = [
  ('विज्ञान', 'Science'),
  ('गणित', 'Mathematics'),
  ('सामाजिक अध्ययन', 'Social Studies'),
  ('नेपाली', 'Nepali'),
  ('अङ्ग्रेजी', 'English'),
];
const curriculumGrades = [8, 9, 10];

List<CurriculumTopic> curriculumFor(int grade, String subject) =>
    officialUnits[(grade, subject)] ?? const [];

/// One credit hour is 32 hours of teaching. The hours are the official ones.
int officialCreditHours(int grade, String subject) =>
    curriculumFor(grade, subject).fold(0, (sum, u) => sum + u.hours) ~/ 32;

/// Our suggestion, not part of the curriculum: 32 teaching weeks, fewer in
/// months with enrolment, Dashain, Tihar or final revision. Chaitra is for exams.
const _weeksInMonth = [2, 4, 3, 3, 4, 2, 2, 4, 3, 3, 2, 0];
const teachingWeeks = 32;

/// First and last teaching week, with the Bikram Sambat months they fall in.
typedef WeekSpan = ({int first, int last, int firstMonth, int lastMonth});

int _monthOf(int week) {
  var left = week;
  for (var m = 0; m < 12; m++) {
    left -= _weeksInMonth[m];
    if (left <= 0) return m + 1;
  }
  return 12;
}

/// Shares the weeks between the units in proportion to their hours.
List<WeekSpan> suggestedWeeks(List<CurriculumTopic> units) {
  final total = units.fold(0, (sum, u) => sum + u.hours);
  final spans = <WeekSpan>[];
  var done = 0;
  for (final u in units) {
    final first = done * teachingWeeks ~/ total + 1;
    done += u.hours;
    final last = (done * teachingWeeks + total - 1) ~/ total;
    spans.add((
      first: first,
      last: last,
      firstMonth: _monthOf(first),
      lastMonth: _monthOf(last),
    ));
  }
  return spans;
}
