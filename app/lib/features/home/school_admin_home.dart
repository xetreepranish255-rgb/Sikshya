import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class SchoolAdminHome extends StatelessWidget {
  const SchoolAdminHome({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.of(context).backend;
    final holidays = session.weeklyHolidays.toList()..sort();
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: session.displaySchool(s.ne)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<SchoolDashboard>(
            load: backend.schoolDashboard,
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.school),
                InfoRow(title: s.students, trailing: _count(s, data.students)),
                InfoRow(title: s.teachers, trailing: _count(s, data.teachers)),
                InfoRow(title: s.sections, trailing: _count(s, data.sections)),
                InfoRow(
                  title: s.weeklyHoliday,
                  detail: holidays.map(s.weekday).join(', '),
                ),
                if (data.consentMissing + data.unassignedSubjects > 0)
                  SectionTitle(s.attention),
                if (data.consentMissing > 0)
                  InfoRow(
                    title: s.consentMissing,
                    trailing: Tag(s.n(data.consentMissing), color: AppColors.marigold),
                  ),
                if (data.unassignedSubjects > 0)
                  InfoRow(
                    title: s.unassigned,
                    trailing: Tag(s.n(data.unassignedSubjects), color: AppColors.marigold),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _count(S s, int value) => Text(s.n(value),
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800));
}
