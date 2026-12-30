import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

/// Today's timetable with the current class highlighted.
class PeriodList extends StatelessWidget {
  const PeriodList({
    super.key,
    required this.periods,
    required this.weeklyHolidays,
    required this.title,
    required this.detail,
    this.onTap,
  });

  final List<ClassPeriod> periods;
  final Set<int> weeklyHolidays;
  final String Function(ClassPeriod) title;
  final String Function(ClassPeriod) detail;
  final void Function(ClassPeriod)? onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = AppScope.of(context).now;
    if (weeklyHolidays.contains(now.weekday)) return Notice(s.noClasses);
    return Column(
      children: [for (final p in periods) _row(s, p, p.stateAt(now))],
    );
  }

  Widget _row(S s, ClassPeriod p, PeriodState state) {
    final current = state == PeriodState.now;
    final quiet = current ? AppColors.navy : AppColors.muted;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: current ? AppColors.marigold : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(s.clock(p.startMinute),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: quiet)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title(p),
                    style: const TextStyle(
                        fontSize: 17, height: 1.3, fontWeight: FontWeight.w600)),
                Text(detail(p), style: TextStyle(fontSize: 14, height: 1.35, color: quiet)),
              ],
            ),
          ),
          if (state != PeriodState.upcoming) ...[
            const SizedBox(width: 8),
            Text(
              current ? s.now : s.finished,
              style: TextStyle(
                fontSize: 14,
                color: quiet,
                fontWeight: current ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
          if (onTap != null) Icon(Icons.chevron_right, color: quiet),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(
      key: Key('period-${p.startMinute}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => onTap!(p),
      child: row,
    );
  }
}
