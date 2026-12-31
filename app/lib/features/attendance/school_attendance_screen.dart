import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'attendance_screen.dart';

/// Shows the office which classes have taken attendance, and how many came.
class SchoolAttendanceScreen extends StatefulWidget {
  const SchoolAttendanceScreen({super.key});

  @override
  State<SchoolAttendanceScreen> createState() => _SchoolAttendanceScreenState();
}

class _SchoolAttendanceScreenState extends State<SchoolAttendanceScreen> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final days = recentSchoolDays(app.now, app.session?.weeklyHolidays ?? const {});
    final day = _day ?? days.firstOrNull;
    return Scaffold(
      appBar: appBar(s.attendance),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.whichDay),
              ChoiceWrap<DateTime>(
                options: days,
                selected: day,
                label: s.shortDate,
                id: (d) => 'day-${d.month}-${d.day}',
                onPick: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: 12),
              if (day != null)
                AsyncView<List<SectionAttendance>>(
                  key: ValueKey(day),
                  load: () => app.backend.schoolAttendance(day),
                  builder: (context, list) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (list.isEmpty) Notice(s.noStudents),
                      for (final c in list)
                        InfoRow(
                          title: s.className(c.grade, c.section),
                          trailing: Tag(
                              c.present == null
                                  ? s.notTaken
                                  : s.presentOf(c.present!, c.students),
                              color:
                                  c.present == null ? AppColors.marigold : AppColors.tint),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
