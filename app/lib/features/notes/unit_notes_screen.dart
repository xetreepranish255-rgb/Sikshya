import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import 'edit_note_screen.dart';

/// Pages where the papers named under the questions can be read.
String _papersPage(String unitId) => unitId.startsWith('g8-english-')
    ? 'ibs.neb.gov.np/mod/resource/view.php?id=25'
    : unitId.startsWith('g10-english-')
    ? 'seepapers-com.pages.dev/see/english/question-paper/2080/bagmati'
    : unitId.startsWith('g10-nepali-')
    ? 'nebgpacalculator.com/see-2082-compulsory-nepali-question-paper'
    : unitId.startsWith('g8-')
    ? 'subeshyadav.com.np/blog/ble-past-year-questions-class-8'
    : 'subeshyadav.com.np/blog/see-past-year-question-papers-pdf-download-all-subject';

class UnitNotesScreen extends StatelessWidget {
  const UnitNotesScreen({super.key, required this.unit});

  final CurriculumTopic unit;

  void _edit(BuildContext context, {OwnNote? note, required bool question}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => EditNoteScreen(unitId: unit.id, note: note, withQuestion: question),
      ));

  Future<void> _delete(BuildContext context, OwnNote note) async {
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    final messenger = ScaffoldMessenger.of(context);
    if (!await askFirst(context, question: s.deleteNoteQuestion, yes: s.delete)) return;
    try {
      await app.backend.deleteNote(note.id);
      app.dataChanged();
    } on BackendException {
      messenger.showSnackBar(SnackBar(content: Text(s.noConnection)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    String pick((String, String) t) => s.ne ? t.$1 : t.$2;
    return Scaffold(
      appBar: appBar(pick((unit.titleNe, unit.title))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<UnitNotes>(
            key: ValueKey(app.dataVersion),
            load: () => app.backend.unitNotes(unit.id),
            builder: (context, notes) {
              final ready = notes.ready;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Notice(ready == null && notes.topics.isEmpty
                      ? s.noReadyNotes
                      : '${s.teachersOnly} ${s.checkNotes}'),
                  if (ready != null) ...[
                    SectionTitle(s.mainPoints),
                    SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [for (final p in ready.points) _Point(pick(p))],
                      ),
                    ),
                  ],
                  if (notes.topics.length == unit.parts.length) ...[
                    SectionTitle(s.topicByTopic),
                    Text(s.tapTopic,
                        style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 8),
                    for (final (i, t) in notes.topics.indexed)
                      _TopicCard(
                        key: Key('topic-$i'),
                        title: '${s.n(i + 1)}. ${pick(unit.parts[i])}',
                        explain: pick(t.explain),
                        activity: t.activity == null ? null : pick(t.activity!),
                      ),
                  ],
                  if (ready != null) ...[
                    SectionTitle(s.questionsAnswers),
                    Text(s.tapForAnswer,
                        style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 8),
                    for (final (i, q) in ready.questions.indexed)
                      _QuestionCard(
                        key: Key('question-$i'),
                        question: '${s.n(i + 1)}. ${pick(q.question)}',
                        answer: pick(q.answer),
                      ),
                  ],
                  if (notes.exam.isNotEmpty) ...[
                    SectionTitle(s.examPractice),
                    Notice(s.examPracticeNote),
                    const SizedBox(height: 10),
                    for (final (i, q) in notes.exam.indexed)
                      _QuestionCard(
                        key: Key('exam-$i'),
                        question: '${s.n(i + 1)}. ${pick(q.question)}',
                        answer: pick(q.answer),
                        detail: [
                          s.marks(q.marks),
                          if (q.papers.isNotEmpty) s.cameIn(q.papers.join(', ')),
                        ].join('\n'),
                      ),
                    if (notes.exam.any((q) => q.papers.isNotEmpty))
                      SelectableText('${s.examSources}\n${_papersPage(unit.id)}',
                          style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  ],
                  SectionTitle(s.myNotes),
                  for (final n in notes.own) _own(context, s, n),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    key: const Key('add-note'),
                    onPressed: () => _edit(context, question: false),
                    icon: const Icon(Icons.note_add_outlined),
                    label: Text(s.addNote, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const Key('add-question'),
                    onPressed: () => _edit(context, question: true),
                    icon: const Icon(Icons.quiz_outlined),
                    label: Text(s.addQuestion, textAlign: TextAlign.center),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _own(BuildContext context, S s, OwnNote n) => Padding(
        key: Key(n.id),
        padding: const EdgeInsets.only(bottom: 10),
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (n.question.isNotEmpty)
                Text(n.question,
                    style: const TextStyle(
                        fontSize: 16, height: 1.45, fontWeight: FontWeight.w700)),
              Text(n.text, style: const TextStyle(fontSize: 16, height: 1.5)),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: Key('edit-${n.id}'),
                    tooltip: s.editNote,
                    onPressed: () => _edit(context, note: n, question: n.question.isNotEmpty),
                    icon: const Icon(Icons.edit_outlined, color: AppColors.green),
                  ),
                  IconButton(
                    key: Key('delete-${n.id}'),
                    tooltip: s.delete,
                    onPressed: () => _delete(context, n),
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Point extends StatelessWidget {
  const _Point(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 9, right: 10),
              child: Icon(Icons.circle, size: 7, color: AppColors.green),
            ),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16, height: 1.5))),
          ],
        ),
      );
}

/// The answer stays closed, so the page can be open while the class thinks.
class _TopicCard extends StatelessWidget {
  const _TopicCard({super.key, required this.title, required this.explain, this.activity});

  final String title;
  final String explain;
  final String? activity;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(text,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.green)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Text(title,
              style: const TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
          children: [
            label(s.howToExplain),
            Text(explain, style: const TextStyle(fontSize: 16, height: 1.6)),
            if (activity != null) ...[
              const SizedBox(height: 12),
              label(s.exampleActivity),
              Notice(activity!, color: AppColors.tint),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard(
      {super.key, required this.question, required this.answer, this.detail = ''});

  final String question;
  final String answer;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SoftCard(
          padding: EdgeInsets.zero,
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            title: Text(question,
                style: const TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
            subtitle: detail.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(detail,
                        style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.muted)),
                  ),
            children: [Notice(answer, color: AppColors.tint)],
          ),
        ),
      );
}
