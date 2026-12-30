import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'ask_screen.dart';
import 'question_screen.dart';

/// The same list for all three roles. The backend decides what is in it.
class QuestionsTab extends StatelessWidget {
  const QuestionsTab({super.key, required this.role});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.mainDate(app.now), title: s.questions),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (role == AppRole.student)
                FilledButton.icon(
                  key: const Key('ask'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AskScreen()),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(s.askTeacher),
                ),
              AsyncView<List<Question>>(
                key: ValueKey(app.dataVersion),
                load: app.backend.questions,
                builder: (context, list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Notice(s.noQuestions),
                      ),
                    for (final (title, items) in _groups(s, list))
                      if (items.isNotEmpty) ...[
                        SectionTitle(title),
                        for (final q in items) _row(context, s, q),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<(String, List<Question>)> _groups(S s, List<Question> list) {
    if (role == AppRole.schoolAdmin) {
      return [
        (s.reported, list.where((q) => q.reportReason != null).toList()),
        (s.allConversations, list.where((q) => q.reportReason == null).toList()),
      ];
    }
    return [
      (
        role == AppRole.teacher ? s.waitingForYou : s.waitingForTeacher,
        list.where((q) => !q.answered).toList()
      ),
      (s.answered, list.where((q) => q.answered).toList()),
    ];
  }

  Widget _row(BuildContext context, S s, Question q) {
    final c = q.teacher.taughtClass;
    final student = s.ne ? q.studentNameNe : q.studentName;
    final teacher = s.ne ? q.teacher.nameNe : q.teacher.name;
    final subject = s.ne ? c.subjectNe : c.subject;
    final place = s.className(c.grade, c.section);
    return InfoRow(
      key: Key('question-${q.id}'),
      title: q.messages.first.text,
      detail: switch (role) {
        AppRole.student => '$teacher, $subject',
        AppRole.teacher => '$student, $place',
        _ => '$student, $place\n$teacher, $subject',
      },
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => QuestionScreen(questionId: q.id)),
      ),
    );
  }
}
