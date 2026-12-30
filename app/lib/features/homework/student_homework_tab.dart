import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'answer_screen.dart';
import 'homework_detail_screen.dart';

class StudentHomeworkTab extends StatelessWidget {
  const StudentHomeworkTab({super.key});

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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<List<StudentHomework>>(
            key: ValueKey(app.dataVersion),
            load: app.backend.myHomework,
            builder: (context, list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Notice(s.noHomeworkYet),
                  ),
                for (final (title, items) in [
                  (s.toDo, list.where((h) => h.toDo)),
                  (s.handedInWaiting, list.where((h) => h.submission?.waiting ?? false)),
                  (s.reviewedWork, list.where((h) => h.submission?.finished ?? false)),
                ])
                  if (items.isNotEmpty) ...[
                    SectionTitle(title),
                    for (final h in items) StudentHomeworkRow(h),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StudentHomeworkRow extends StatelessWidget {
  StudentHomeworkRow(this.item) : super(key: Key('homework-${item.homework.id}'));

  final StudentHomework item;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final h = item.homework;
    final subject = s.ne ? h.taughtClass.subjectNe : h.taughtClass.subject;
    final days = h.dueOn.difference(dayOf(AppScope.of(context).now)).inDays;
    final result = item.submission?.result;
    final showResult = result != null && !item.submission!.waiting;
    return InfoRow(
      title: h.title,
      detail: '$subject, ${item.toDo ? s.dueIn(days) : s.dueDate(h.dueOn)}',
      trailing: showResult
          ? ResultTag(result)
          : item.toDo && days <= 1
              ? const Icon(Icons.schedule, color: AppColors.error)
              : const Icon(Icons.chevron_right, color: AppColors.muted),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AnswerScreen(item: item)),
      ),
    );
  }
}
