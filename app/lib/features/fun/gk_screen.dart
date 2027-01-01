import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/general_knowledge.dart';
import '../../data/gk_bank.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// Questions of one quiz.
const quizLength = 10;

/// General knowledge: read the questions of a topic, or play a quiz.
class GkScreen extends StatefulWidget {
  const GkScreen({super.key});

  @override
  State<GkScreen> createState() => _GkScreenState();
}

class _GkScreenState extends State<GkScreen> {
  /// Null is every topic together.
  int? _topic = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String text((String, String) t) => s.ne ? t.$1 : t.$2;
    final topic = _topic;
    final questions =
        topic == null ? [for (final t in gkBank) ...t.$2] : gkBank[topic].$2;
    return Scaffold(
      appBar: appBar(s.generalKnowledge),
      // Topics have hundreds of questions, so cards are built as they scroll in.
      body: SafeArea(
        child: ListView.builder(
          primary: false,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: questions.length + 1,
          itemBuilder: (context, i) => i == 0
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(s.gkTopic),
                    ChoiceWrap<int?>(
                      options: [for (var i = 0; i < gkBank.length; i++) i, null],
                      selected: topic,
                      label: (t) => t == null ? s.allTopics : text(gkBank[t].$1),
                      id: (t) => 'gk-${t ?? 'all'}',
                      onPick: (t) => setState(() => _topic = t),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('start-quiz'),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => GkQuizScreen(questions: questions))),
                      child: Text(s.startQuiz(quizLength)),
                    ),
                    if (topic == 0) ...[const SizedBox(height: 12), Notice(s.healthNote)],
                    SectionTitle(s.learnFirst(questions.length)),
                  ],
                )
              : _LearnCard(questions[i - 1]),
        ),
      ),
    );
  }
}

class _LearnCard extends StatelessWidget {
  const _LearnCard(this.question);

  final GkQuestion question;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String text((String, String) t) => s.ne ? t.$1 : t.$2;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text(question.question), style: const TextStyle(fontSize: 16, height: 1.45)),
            const SizedBox(height: 6),
            Text(text(question.right),
                style: const TextStyle(
                    fontSize: 18,
                    height: 1.4,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green)),
            if (question.fact case final fact?)
              Text(text(fact),
                  style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class GkQuizScreen extends StatefulWidget {
  const GkQuizScreen({super.key, required this.questions});

  final List<GkQuestion> questions;

  @override
  State<GkQuizScreen> createState() => _GkQuizScreenState();
}

class _GkQuizScreenState extends State<GkQuizScreen> {
  late List<GkQuestion> _quiz;
  late List<(String, String)> _answers;
  int _index = 0;
  int _score = 0;
  (String, String)? _picked;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _quiz = ([...widget.questions]..shuffle()).take(quizLength).toList();
    _index = _score = 0;
    _open();
  }

  void _open() {
    _picked = null;
    if (_index < _quiz.length) _answers = [..._quiz[_index].answers]..shuffle();
  }

  void _pick((String, String) answer) => setState(() {
        _picked = answer;
        if (answer == _quiz[_index].right) _score++;
      });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String text((String, String) t) => s.ne ? t.$1 : t.$2;
    final done = _index == _quiz.length;
    return Scaffold(
      appBar: appBar(s.quiz),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: done
                ? [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                          color: AppColors.tint, borderRadius: BorderRadius.circular(18)),
                      child: Column(
                        children: [
                          Text(s.marksOf(_score.toDouble(), _quiz.length),
                              key: const Key('quiz-score'),
                              style: const TextStyle(
                                  fontSize: 40, fontWeight: FontWeight.w800)),
                          Text(s.quizPraise(_score, _quiz.length),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 17, height: 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                        key: const Key('again'),
                        onPressed: () => setState(_start),
                        child: Text(s.playAgain)),
                    const SizedBox(height: 10),
                    OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(s.backToLearning)),
                  ]
                : [
                    Text('${s.questionOf(_index + 1, _quiz.length)}   ${s.right(_score)}',
                        style: const TextStyle(fontSize: 15, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    Text(text(_quiz[_index].question),
                        key: const Key('quiz-question'),
                        style: const TextStyle(
                            fontSize: 21, height: 1.45, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    for (final (i, a) in _answers.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _Answer(
                          key: Key('answer-$i'),
                          text: text(a),
                          right: _picked == null ? null : a == _quiz[_index].right,
                          picked: a == _picked,
                          onTap: () => _pick(a),
                        ),
                      ),
                    if (_picked != null) ...[
                      const SizedBox(height: 4),
                      Notice(
                          '${_picked == _quiz[_index].right ? s.correct : s.notQuite(text(_quiz[_index].right))} '
                          '${_quiz[_index].fact == null ? '' : text(_quiz[_index].fact!)}',
                          color: AppColors.tint),
                      const SizedBox(height: 14),
                      FilledButton(
                        key: const Key('next'),
                        onPressed: () => setState(() {
                          _index++;
                          _open();
                        }),
                        child: Text(s.next),
                      ),
                    ],
                  ],
          ),
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    super.key,
    required this.text,
    required this.right,
    required this.picked,
    required this.onTap,
  });

  final String text;

  /// Null until the question is answered.
  final bool? right;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final answered = right != null;
    // Marked with a sign as well as a colour.
    final sign = right == true
        ? Icons.check_circle
        : picked
            ? Icons.cancel
            : null;
    return Semantics(
      button: true,
      child: Material(
        color: right == true ? AppColors.tint : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
              width: right == true || picked ? 2 : 1,
              color: right == true
                  ? AppColors.green
                  : picked
                      ? AppColors.error
                      : AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                    child: Text(text, style: const TextStyle(fontSize: 17, height: 1.35))),
                if (sign != null)
                  Icon(sign, color: right == true ? AppColors.green : AppColors.error),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
