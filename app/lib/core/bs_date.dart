/// Bikram Sambat dates.
///
/// Month lengths change every year and cannot be calculated, so they come from
/// a table. Only years checked against a published calendar are listed. In
/// production this table is downloaded from `bs_months`, which means a new year
/// needs no app update. Outside the table [BsDate.fromAd] returns null and the
/// app shows the Gregorian date instead of a guess.
class BsDate {
  const BsDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static final Map<int, (DateTime, List<int>)> _years = {
    2083: (
      DateTime.utc(2026, 4, 14),
      const [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
    ),
  };

  static BsDate? fromAd(DateTime date) {
    final target = DateTime.utc(date.year, date.month, date.day);
    for (final entry in _years.entries) {
      final (start, lengths) = entry.value;
      var remaining = target.difference(start).inDays;
      if (remaining < 0) continue;
      for (var i = 0; i < lengths.length; i++) {
        if (remaining < lengths[i]) {
          return BsDate(entry.key, i + 1, remaining + 1);
        }
        remaining -= lengths[i];
      }
    }
    return null;
  }

  /// Null for a year without a checked calendar.
  static int? daysInMonth(int year, int month) => _years[year]?.$2[month - 1];

  DateTime? toAd() {
    final entry = _years[year];
    if (entry == null || month < 1 || month > 12) return null;
    final (start, lengths) = entry;
    if (day < 1 || day > lengths[month - 1]) return null;
    var offset = day - 1;
    for (var i = 0; i < month - 1; i++) {
      offset += lengths[i];
    }
    return start.add(Duration(days: offset));
  }

  @override
  bool operator ==(Object other) =>
      other is BsDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day BS';
}

/// Current wall-clock time in Nepal (UTC+5:45), wherever the phone is set.
DateTime nepalTime(DateTime instant) =>
    instant.toUtc().add(const Duration(hours: 5, minutes: 45));

/// The calendar day of [time], ignoring the clock.
DateTime dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

/// The next [count] teaching days from [from], skipping weekly holidays.
List<DateTime> teachingDays(DateTime from, Set<int> weeklyHolidays, int count) {
  final days = <DateTime>[];
  // The limit also ends the search if every weekday were marked as a holiday.
  for (var i = 0; i < count * 7 && days.length < count; i++) {
    final day = dayOf(from).add(Duration(days: i));
    if (!weeklyHolidays.contains(day.weekday)) days.add(day);
  }
  return days;
}

const _devanagari = '०१२३४५६७८९';

String toNepaliDigits(String text) => text.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => _devanagari[int.parse(m[0]!)],
    );

/// Matches the rule in the database: a Nepali mobile number in either script.
bool hasMobileNumber(String text) =>
    RegExp('9[ -]?[678]([ -]?[0-9]){8}').hasMatch(toAsciiDigits(text));

/// Lets people type ९८ or 98 in any number field.
String toAsciiDigits(String text) => text.replaceAllMapped(
      RegExp('[०-९]'),
      (m) => _devanagari.indexOf(m[0]!).toString(),
    );
