import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../attendance/attendance_screen.dart';
import '../lesson_plans/new_plan_screen.dart';
import '../lesson_plans/plan_screen.dart';
import 'period_list.dart';

/// The teacher's classes today, and whether each has a lesson plan.
class ClassesTab extends StatelessWidget {
  const ClassesTab({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.todaysClasses),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: FilledButton(
            key: const Key('take-attendance'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const AttendanceScreen())),
            child: Text(s.takeAttendance),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: AsyncView<TeacherDashboard>(
            key: ValueKey(app.dataVersion),
            load: app.backend.teacherDashboard,
            builder: (context, data) => PeriodList(
              periods: data.periods,
              weeklyHolidays: session.weeklyHolidays,
              title: (p) =>
                  '${s.ne ? p.subjectNe : p.subject}, ${s.className(p.grade, p.section)}',
              detail: (p) => p.hasPlan ? s.planReady : s.planMissing,
              onTap: (p) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => p.planId == null
                      ? NewPlanScreen(sectionId: p.sectionId)
                      : PlanScreen(planId: p.planId!),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
