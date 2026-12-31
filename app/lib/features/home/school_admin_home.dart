import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../attendance/school_attendance_screen.dart';
import '../notices/new_notice_screen.dart';
import '../notices/notices_screen.dart';
import '../results/school_results_screen.dart';
import '../subjects/subjects_screen.dart';
import 'home_header.dart';

class SchoolAdminHome extends StatelessWidget {
  const SchoolAdminHome({super.key, required this.session, required this.openQuestions});

  final Session session;
  final VoidCallback openQuestions;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final backend = app.backend;
    final holidays = session.weeklyHolidays.toList()..sort();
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
          child: AsyncView<SchoolDashboard>(
            key: ValueKey(app.dataVersion),
            load: backend.schoolDashboard,
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.notices),
                const LatestNotice(),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('home-write-notice'),
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const NewNoticeScreen())),
                  child: Text(s.writeNotice),
                ),
                const SizedBox(height: 8),
                InfoRow(
                  key: const Key('open-marksheets'),
                  title: s.marksheets,
                  detail: s.marksheetsDetail,
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SchoolResultsScreen())),
                ),
                InfoRow(
                  key: const Key('open-attendance'),
                  title: s.attendance,
                  detail: s.attendanceDetail,
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SchoolAttendanceScreen())),
                ),
                InfoRow(
                  key: const Key('open-subjects'),
                  title: s.subjects,
                  detail: s.subjectsDetail,
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const SubjectsScreen())),
                ),
                SectionTitle(s.school),
                InfoRow(title: s.students, trailing: _count(s, data.students)),
                InfoRow(title: s.teachers, trailing: _count(s, data.teachers)),
                InfoRow(title: s.sections, trailing: _count(s, data.sections)),
                InfoRow(
                  title: s.weeklyHoliday,
                  detail: holidays.map(s.weekday).join(', '),
                ),
                if (data.consentMissing + data.unassignedSubjects + data.reports > 0)
                  SectionTitle(s.attention),
                if (data.reports > 0)
                  InfoRow(
                    key: const Key('open-reports'),
                    title: s.reportedConversations,
                    trailing: Tag(s.n(data.reports), color: AppColors.marigold),
                    onTap: openQuestions,
                  ),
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
