import 'curriculum_2078.dart';
import 'models.dart';

/// Grade 8 has no official list in the app yet, so it keeps one sample.
const _sampleUnits = [
  CurriculumTopic(
    id: 'g8-science-1',
    number: 1,
    title: 'Sound and vibration',
    titleNe: 'ध्वनि र कम्पन',
    hours: 4,
    parts: [('ध्वनि र कम्पन', 'Sound and vibration')],
  ),
];

List<CurriculumTopic> curriculumFor(TaughtClass c) =>
    curriculum2078[(c.grade, c.subject)] ??
    (c.grade == 8 && c.subject == 'Science' ? _sampleUnits : const []);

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
