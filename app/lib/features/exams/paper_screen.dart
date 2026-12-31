import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/paper.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// A finished paper. The teacher can change questions, see the answers and copy
/// it into another app to print or send.
class PaperScreen extends StatefulWidget {
  const PaperScreen({
    super.key,
    required this.quiz,
    required this.grade,
    required this.subject,
    required this.bank,
    required this.target,
    required this.first,
  });

  final bool quiz;
  final int grade;
  final (String, String) subject;
  final List<BankQuestion> bank;
  final int target;
  final List<BankQuestion> first;

  @override
  State<PaperScreen> createState() => _PaperScreenState();
}

class _PaperScreenState extends State<PaperScreen> {
  final _random = Random();
  late List<BankQuestion> _paper = widget.first;
  bool _answers = false;

  /// Null follows the language of the app.
  bool? _nepali;

  /// Questions of the language subjects are the same in both app languages.
  bool get _hasTwoLanguages => !const ['Nepali', 'English'].contains(widget.subject.$2);

  /// The language of the paper itself, not of the buttons around it.
  S _paperText(S s) => S(switch (widget.subject.$2) {
        'Nepali' => true,
        'English' => false,
        _ => _nepali ?? s.ne,
      });

  void _swap(int index) {
    final options = swapsFor(_paper[index], _paper, widget.bank);
    setState(() => _paper = [..._paper]..[index] = options[_random.nextInt(options.length)]);
  }

  String _title(S t) => '${t.className(widget.grade, '').trim()}, '
      '${t.ne ? widget.subject.$1 : widget.subject.$2}';

  String _asText(S t, String school, {required bool key}) {
    final lines = [
      school,
      _title(t),
      if (key) t.answerKey else widget.quiz ? t.quickQuiz : t.testPaper,
      '${t.fullMarks}: ${t.n(totalMarks(_paper))}',
      if (!key) ...['${t.time}: ________', '${t.studentName}: ________________  ${t.roll}: ______'],
      '',
    ];
    for (final (i, q) in _paper.indexed) {
      final text = key ? q.answer : q.question;
      lines
        ..add('${t.n(i + 1)}. ${t.ne ? text.$1 : text.$2}${key ? '' : ' [${t.n(q.marks)}]'}')
        ..add('');
    }
    return lines.join('\n').trimRight();
  }

  Future<void> _copy(String text, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = S.of(context).cannotCopy;
    var message = done;
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on Exception {
      message = failed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = _paperText(s);
    final session = AppScope.of(context).session;
    final school = (t.ne ? session?.schoolNameNe : session?.schoolName) ?? '';
    final total = totalMarks(_paper);
    return Scaffold(
      appBar: appBar(widget.quiz ? s.quickQuiz : s.testPaper),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(_title(t),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              ),
              Text('${t.fullMarks}: ${t.n(total)}',
                  key: const Key('paper-total'), style: const TextStyle(fontSize: 16, height: 1.6)),
              if (total < widget.target) ...[
                const SizedBox(height: 8),
                Notice(widget.quiz ? s.fewerQuestions(total) : s.fewerMarks(total, widget.target)),
              ],
              if (_hasTwoLanguages) ...[
                SectionTitle(s.paperLanguage),
                ChoiceWrap<bool>(
                  options: const [true, false],
                  selected: t.ne,
                  label: (nepali) => nepali ? 'नेपाली' : 'English',
                  id: (nepali) => nepali ? 'paper-in-nepali' : 'paper-in-english',
                  onPick: (nepali) => setState(() => _nepali = nepali),
                ),
              ],
              SwitchListTile(
                key: const Key('show-answers'),
                contentPadding: EdgeInsets.zero,
                title: Text(s.showAnswers, style: const TextStyle(fontSize: 16)),
                value: _answers,
                onChanged: (on) => setState(() => _answers = on),
              ),
              for (final (i, q) in _paper.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    child: Column(
                      key: Key('paper-question-$i'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('${t.n(i + 1)}. ${t.ne ? q.question.$1 : q.question.$2}',
                            style: const TextStyle(
                                fontSize: 16, height: 1.5, fontWeight: FontWeight.w600)),
                        if (_answers) ...[
                          const SizedBox(height: 10),
                          Notice(t.ne ? q.answer.$1 : q.answer.$2, color: AppColors.tint),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Text('${t.marks(q.marks)}, ${s.unitNumber(q.unit)}',
                                  style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                            ),
                            if (swapsFor(q, _paper, widget.bank).isNotEmpty)
                              TextButton(
                                key: Key('swap-$i'),
                                onPressed: () => _swap(i),
                                child: Text(s.changeQuestion),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('copy-paper'),
                onPressed: () => _copy(_asText(t, school, key: false), s.paperCopied),
                child: Text(s.copyPaper),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('copy-answers'),
                onPressed: () => _copy(_asText(t, school, key: true), s.answersCopied),
                child: Text(s.copyAnswers),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('new-paper'),
                onPressed: () => setState(
                    () => _paper = makePaper(widget.bank, widget.target, _random)),
                child: Text(s.newQuestions),
              ),
              const SizedBox(height: 16),
              Notice(s.paperNote),
            ],
          ),
        ),
      ),
    );
  }
}
