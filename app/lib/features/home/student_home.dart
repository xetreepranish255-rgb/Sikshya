import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../homework/student_homework_tab.dart';
import '../fun/fun_rows.dart';
import '../notices/notices_screen.dart';
import '../results/results_list.dart';
import '../textbooks/textbooks_screen.dart';
import 'home_header.dart';
import 'period_list.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final backend = app.backend;
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: HomeHeader(session: session),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<StudentDashboard>(
            key: ValueKey(app.dataVersion),
            load: backend.studentDashboard,
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.notices),
                const LatestNotice(),
                InfoRow(
                  key: const Key('my-results'),
                  title: s.myResults,
                  detail: s.myResultsDetail,
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ResultsScreen(
                          title: s.myResults,
                          studentId: session.userId,
                          name: session.name,
                          nameNe: session.nameNe))),
                ),
                SectionTitle(s.homework),
                if (data.homework.isEmpty) Notice(s.noHomework),
                for (final h in data.homework) StudentHomeworkRow(h),
                SectionTitle(s.todaysClasses),
                PeriodList(
                  periods: data.periods,
                  weeklyHolidays: session.weeklyHolidays,
                  title: (p) => s.ne ? p.subjectNe : p.subject,
                  detail: (p) => s.room(p.room),
                ),
                const FunRows(),
                SectionTitle(s.resources),
                InfoRow(
                  key: const Key('textbooks'),
                  title: s.textbooks,
                  detail: s.textbooksDetail,
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const TextbooksScreen()),
                  ),
                ),
                for (final r in data.resources)
                  InfoRow(
                    title: s.ne ? r.titleNe : r.title,
                    detail: s.ne ? r.subjectNe : r.subject,
                    trailing: Tag(s.sizeMb(r.sizeMb), color: AppColors.pale),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
