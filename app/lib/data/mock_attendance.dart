import 'backend.dart';
import 'mock_homework.dart';
import 'models.dart';

/// Attendance for the prototype, with the same rules as the database: one entry
/// for each student and school day, which can be corrected for a week.
class AttendanceStore {
  AttendanceStore({required DateTime today, required Set<int> weeklyHolidays}) {
    for (var back = 30; back >= 1; back--) {
      final day = today.subtract(Duration(days: back));
      if (weeklyHolidays.contains(day.weekday)) continue;
      for (final (i, s) in mockStudents.indexed) {
        // Invented, but the same every time. Bikash is often away.
        final away = s.id == 'student-0912' ? back % 3 == 0 : (back * 7 + i * 5) % 23 == 0;
        final leave = (back * 5 + i * 3) % 29 == 0;
        _book[(s.id, day)] = away
            ? Presence.absent
            : leave
                ? Presence.leave
                : Presence.present;
      }
    }
  }

  final _book = <(String, DateTime), Presence>{};

  static Iterable<String> _in(String sectionId) =>
      mockStudents.where((s) => s.sectionId == sectionId).map((s) => s.id);

  static List<String> get sections => {for (final s in mockStudents) s.sectionId}.toList();

  /// Empty when nobody has taken attendance that day.
  Map<String, Presence> of(String sectionId, DateTime day) => {
        for (final id in _in(sectionId))
          if (_book[(id, day)] case final presence?) id: presence,
      };

  void save(String sectionId, DateTime day, Map<String, Presence> entries,
      {required DateTime today, required Set<int> weeklyHolidays}) {
    final age = today.difference(day).inDays;
    final students = _in(sectionId).toSet();
    final valid = age >= 0 &&
        age <= attendanceDays &&
        !weeklyHolidays.contains(day.weekday) &&
        entries.length == students.length &&
        students.containsAll(entries.keys);
    if (!valid) throw const BackendException(BackendError.notAllowed);
    entries.forEach((id, presence) => _book[(id, day)] = presence);
  }

  AttendanceRecord record(String studentId) {
    final days = [
      for (final MapEntry(:key, :value) in _book.entries)
        if (key.$1 == studentId) (key.$2, value),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return AttendanceRecord(days);
  }
}
