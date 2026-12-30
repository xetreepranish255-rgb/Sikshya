import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'homework_detail_screen.dart';
import 'new_homework_screen.dart';

class TeacherHomeworkTab extends StatelessWidget {
  const TeacherHomeworkTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.mainDate(app.now), title: s.homework),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                key: const Key('new-homework'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const NewHomeworkScreen()),
                ),
                icon: const Icon(Icons.add),
                label: Text(s.newHomework),
              ),
              const SizedBox(height: 12),
              AsyncView<List<HomeworkProgress>>(
                key: ValueKey(app.dataVersion),
                load: app.backend.homeworkList,
                builder: (context, list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty) Notice(s.noHomeworkSet),
                    for (final p in list) _row(context, s, p),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, S s, HomeworkProgress p) {
    final h = p.homework;
    return InfoRow(
      key: Key('homework-${h.id}'),
      title: h.title,
      detail: '${s.className(h.taughtClass.grade, h.taughtClass.section)}, '
          '${s.dueDate(h.dueOn)}\n${s.handedIn(p.submissions.length, p.total)}',
      trailing:
          p.waiting > 0 ? Tag(s.toCheck(p.waiting), color: AppColors.marigold) : null,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => HomeworkDetailScreen(homeworkId: h.id)),
      ),
    );
  }
}
