import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// Bikram Sambat month with the Gregorian day in small print.
class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key, required this.weeklyHolidays});

  final Set<int> weeklyHolidays;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  /// Null until the person moves away from the current month.
  BsDate? _shown;

  void _move(BsDate from, int by) {
    final m = from.month - 1 + by;
    setState(() => _shown = BsDate(from.year + (m < 0 ? -1 : m ~/ 12), m % 12 + 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final today = BsDate.fromAd(AppScope.of(context).now);
    final shown = _shown ?? today;
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.calendar),
        Padding(
          padding: const EdgeInsets.all(20),
          child: shown == null ? Notice(s.noCalendar) : _month(s, shown, today),
        ),
      ],
    );
  }

  Widget _month(S s, BsDate shown, BsDate? today) {
    final days = BsDate.daysInMonth(shown.year, shown.month) ?? 0;
    final first = BsDate(shown.year, shown.month, 1).toAd();
    if (first == null) return Notice(s.noCalendar);
    // Weeks start on Sunday, as on calendars in Nepal.
    final blanks = first.weekday % 7;
    bool exists(int by) {
      final m = shown.month - 1 + by;
      return BsDate.daysInMonth(shown.year + (m < 0 ? -1 : m ~/ 12), m % 12 + 1) != null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftCard(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('previous-month'),
                    tooltip: s.previousMonth,
                    onPressed: exists(-1) ? () => _move(shown, -1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(s.monthName(shown.year, shown.month),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    key: const Key('next-month'),
                    tooltip: s.nextMonth,
                    onPressed: exists(1) ? () => _move(shown, 1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final weekday in const [7, 1, 2, 3, 4, 5, 6])
                    Expanded(
                      child: Text(s.weekdayShort(weekday),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _color(weekday))),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (var start = 1 - blanks; start <= days; start += 7)
                Row(
                  children: [
                    for (var d = start; d < start + 7; d++)
                      Expanded(
                        child: d < 1 || d > days
                            ? const SizedBox(height: 52)
                            : _day(s, d, first.add(Duration(days: d - 1)),
                                today == BsDate(shown.year, shown.month, d)),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Notice(s.calendarNote),
      ],
    );
  }

  Color _color(int weekday) =>
      widget.weeklyHolidays.contains(weekday) ? AppColors.error : AppColors.ink;

  Widget _day(S s, int day, DateTime ad, bool today) => Semantics(
        label: s.mainDate(ad),
        excludeSemantics: true,
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: today ? AppColors.green : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(s.n(day),
                    style: TextStyle(
                        fontSize: 18,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: today ? Colors.white : _color(ad.weekday))),
                Text('${ad.day}',
                    style: TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: today ? Colors.white : AppColors.muted)),
              ],
            ),
          ),
        ),
      );
}
