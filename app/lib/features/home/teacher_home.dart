import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../lesson_plans/new_plan_screen.dart';
import '../lesson_plans/plan_screen.dart';
import 'period_list.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key, required this.session, required this.openHomework, required this.openQuestions});

  final Session session;
  final VoidCallback openHomework;
  final VoidCallback openQuestions;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final backend = app.backend;
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.hello(session.displayName(s.ne))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<TeacherDashboard>(
            key: ValueKey(app.dataVersion),
            load: backend.teacherDashboard,
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.todaysClasses),
                PeriodList(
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
                SectionTitle(s.waiting),
                InfoRow(
                  key: const Key('open-homework'),
                  title: s.homeworkToReview,
                  trailing: Tag(s.n(data.toReview)),
                  onTap: openHomework,
                ),
                InfoRow(
                  key: const Key('open-questions'),
                  title: s.studentQuestions,
                  trailing: Tag(s.n(data.openQuestions)),
                  onTap: openQuestions,
                ),
                InfoRow(
                  title: s.diary,
                  trailing: data.diaryFilled
                      ? Tag(s.filled, color: AppColors.mint)
                      : Tag(s.notFilled, color: AppColors.marigold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
