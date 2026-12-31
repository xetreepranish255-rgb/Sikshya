import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import '../homework/homework_detail_screen.dart';
import '../results/marks_screen.dart';

/// Test marks, and how many students handed in each homework.
class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.reports),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.testMarks),
              FilledButton(
                key: const Key('enter-marks'),
                onPressed: () => _open(context, const MarksScreen()),
                child: Text(s.enterMarks),
              ),
              AsyncView<List<ClassTest>>(
                key: ValueKey('tests ${app.dataVersion}'),
                load: app.backend.classTests,
                builder: (context, tests) => Column(
                  children: [
                    for (final t in tests)
                      InfoRow(
                        key: Key('open-${t.id}'),
                        title: s.testName(t.exam, t.title),
                        detail: '${s.className(t.taughtClass.grade, t.taughtClass.section)}, '
                            '${s.ne ? t.taughtClass.subjectNe : t.taughtClass.subject}, '
                            '${s.shortDate(t.heldOn)}',
                        trailing: Tag(t.published ? s.published : s.notPublished,
                            color: t.published ? AppColors.tint : AppColors.marigold),
                        onTap: () => _open(context, MarksScreen(test: t)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<List<HomeworkProgress>>(
            key: ValueKey(app.dataVersion),
            load: app.backend.homeworkList,
            builder: (context, list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.handInReport),
                if (list.isEmpty) Notice(s.noHomeworkSet),
                for (final p in list) _card(context, s, p),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Widget _card(BuildContext context, S s, HomeworkProgress p) {
    final h = p.homework;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: Key('report-${h.id}'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => HomeworkDetailScreen(homeworkId: h.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(h.title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  '${s.className(h.taughtClass.grade, h.taughtClass.section)}, '
                  '${s.handedIn(p.submissions.length, p.total)}',
                  style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: p.total == 0 ? 0 : p.submissions.length / p.total,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                  color: AppColors.green,
                  backgroundColor: AppColors.tint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
