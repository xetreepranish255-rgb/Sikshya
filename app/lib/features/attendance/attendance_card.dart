import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// How often one student was at school, for the student, parent and office.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return AsyncView<AttendanceRecord>(
      key: ValueKey('attendance $studentId ${app.dataVersion}'),
      load: () => app.backend.attendanceOf(studentId),
      builder: (context, record) {
        final percent = record.percent;
        if (percent == null) return Notice(s.noAttendance);
        final away = record.days.where((d) => d.$2 != Presence.present);
        return SoftCard(
          child: Column(
            key: const Key('attendance-card'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(s.presentOf(record.count(Presence.present), record.days.length),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 12),
                  Text(s.percent(percent),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: percent / 100,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                color: AppColors.green,
                backgroundColor: AppColors.tint,
              ),
              const SizedBox(height: 8),
              Text(
                  '${s.presence(Presence.absent)}: ${s.n(record.count(Presence.absent))}, '
                  '${s.presence(Presence.leave)}: ${s.n(record.count(Presence.leave))}',
                  style: const TextStyle(fontSize: 15, height: 1.5)),
              for (final (day, presence) in away.take(5))
                Text('${s.shortDate(day)}: ${s.presence(presence)}',
                    style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.muted)),
              if (percent < examAttendancePercent) ...[
                const SizedBox(height: 8),
                Notice(s.lowAttendance, color: AppColors.marigold),
              ],
            ],
          ),
        );
      },
    );
  }
}
