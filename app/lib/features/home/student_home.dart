import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'period_list.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.of(context).backend;
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.hello(session.displayName(s.ne))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<StudentDashboard>(
            load: backend.studentDashboard,
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.homework),
                if (data.homework.isEmpty) Notice(s.noHomework),
                for (final h in data.homework)
                  InfoRow(
                    title: s.ne ? h.titleNe : h.title,
                    detail: '${s.ne ? h.subjectNe : h.subject}, ${s.dueIn(h.dueInDays)}',
                    trailing: h.dueInDays <= 1
                        ? const Icon(Icons.schedule, color: AppColors.error)
                        : null,
                  ),
                SectionTitle(s.todaysClasses),
                PeriodList(
                  periods: data.periods,
                  weeklyHolidays: session.weeklyHolidays,
                  title: (p) => s.ne ? p.subjectNe : p.subject,
                  detail: (p) => s.room(p.room),
                ),
                SectionTitle(s.resources),
                for (final r in data.resources)
                  InfoRow(
                    title: s.ne ? r.titleNe : r.title,
                    detail: s.ne ? r.subjectNe : r.subject,
                    trailing: Tag(s.sizeMb(r.sizeMb), color: AppColors.paleSky),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
