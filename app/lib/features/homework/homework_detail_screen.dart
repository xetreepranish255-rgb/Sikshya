import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'review_screen.dart';

/// One homework for its teacher: who has handed in and what needs checking.
class HomeworkDetailScreen extends StatelessWidget {
  const HomeworkDetailScreen({super.key, required this.homeworkId});

  final String homeworkId;

  Future<void> _delete(BuildContext context) async {
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure =
        await askFirst(context, question: s.deleteHomeworkQuestion, yes: s.delete);
    if (!sure) return;
    try {
      await app.backend.deleteHomework(homeworkId);
      navigator.pop();
      app.dataChanged();
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(e.error == BackendError.hasSubmissions
              ? s.cannotDeleteHomework
              : s.noConnection)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: appBar(s.homework, actions: [
        IconButton(
          key: const Key('delete-homework'),
          tooltip: s.delete,
          onPressed: () => _delete(context),
          icon: const Icon(Icons.delete_outline),
        ),
      ]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<HomeworkProgress>(
            key: ValueKey(app.dataVersion),
            load: () => app.backend.homeworkProgress(homeworkId),
            builder: (context, p) => _content(context, s, p),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, S s, HomeworkProgress p) {
    final h = p.homework;
    final waiting = p.submissions.where((x) => x.waiting).toList();
    final checked = p.submissions.where((x) => !x.waiting).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(h.title,
              style: const TextStyle(
                  fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
        ),
        Text(
          '${s.className(h.taughtClass.grade, h.taughtClass.section)}, ${s.dueDate(h.dueOn)}',
          style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        Text(h.instructions, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 18),
        Text(s.handedIn(p.submissions.length, p.total),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: p.total == 0 ? 0 : p.submissions.length / p.total,
            minHeight: 10,
            color: AppColors.ink,
            backgroundColor: AppColors.line,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        if (waiting.isNotEmpty) SectionTitle(s.waitingReview),
        for (final x in waiting) _row(context, s, h, x),
        if (checked.isNotEmpty) SectionTitle(s.reviewedWork),
        for (final x in checked) _row(context, s, h, x),
        if (p.missing.isNotEmpty) ...[
          SectionTitle(s.notHandedIn),
          Text(p.missing.map((m) => s.ne ? m.$2 : m.$1).join(', '),
              style: const TextStyle(fontSize: 16, height: 1.6)),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, S s, Homework h, Submission x) => InfoRow(
        key: Key(x.id),
        title: s.ne ? x.studentNameNe : x.studentName,
        detail: x.isLate(h) ? s.late : s.onTime,
        trailing: x.waiting
            ? const Icon(Icons.chevron_right, color: AppColors.muted)
            : ResultTag(x.result!),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ReviewScreen(homework: h, submission: x)),
        ),
      );
}

class ResultTag extends StatelessWidget {
  const ResultTag(this.result, {super.key});

  final ReviewResult result;

  @override
  Widget build(BuildContext context) => Tag(
        S.of(context).result(result),
        color: switch (result) {
          ReviewResult.understood => AppColors.mint,
          ReviewResult.needsImprovement => AppColors.tint,
          ReviewResult.redo => AppColors.marigold,
        },
      );
}
