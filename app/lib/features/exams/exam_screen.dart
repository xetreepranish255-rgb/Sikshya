import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/curriculum.dart';
import '../../data/models.dart';
import '../../data/paper.dart';
import '../../shared/widgets.dart';
import 'paper_screen.dart';

/// Where a teacher chooses what goes into a test paper or a quick quiz.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  bool _quiz = false;
  int _grade = 9;
  (String, String) _subject = curriculumSubjects.first;

  /// Units left out. Empty means the whole book.
  final _without = <int>{};
  int _marks = 20;
  int _count = 10;

  void _make(List<BankQuestion> all) {
    final bank = [for (final q in all) if (!_without.contains(q.unit)) q];
    final target = _quiz ? _count : _marks;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PaperScreen(
        quiz: _quiz,
        grade: _grade,
        subject: _subject,
        bank: bank,
        target: target,
        first: makePaper(bank, target, Random()),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.read(context).backend;
    return Scaffold(
      appBar: appBar(s.examAndQuiz),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceWrap<bool>(
                options: const [false, true],
                selected: _quiz,
                label: (quiz) => quiz ? s.quickQuiz : s.testPaper,
                id: (quiz) => quiz ? 'kind-quiz' : 'kind-test',
                onPick: (quiz) => setState(() => _quiz = quiz),
              ),
              const SizedBox(height: 10),
              Notice(_quiz ? s.quickQuizNote : s.testPaperNote),
              SectionTitle(s.chooseClass),
              ChoiceWrap<int>(
                options: curriculumGrades,
                selected: _grade,
                label: (g) => s.className(g, '').trim(),
                id: (g) => 'paper-$g',
                onPick: (g) => setState(() {
                  _grade = g;
                  _without.clear();
                }),
              ),
              SectionTitle(s.chooseSubject),
              ChoiceWrap<(String, String)>(
                options: curriculumSubjects,
                selected: _subject,
                label: (t) => s.ne ? t.$1 : t.$2,
                id: (t) => 'paper-${t.$2}',
                onPick: (t) => setState(() {
                  _subject = t;
                  _without.clear();
                }),
              ),
              SectionTitle(_quiz ? s.howManyQuestions : s.fullMarks),
              if (_quiz)
                ChoiceWrap<int>(
                  options: const [5, 10, 15, 20],
                  selected: _count,
                  label: (c) => s.n(c),
                  id: (c) => 'count-$c',
                  onPick: (c) => setState(() => _count = c),
                )
              else
                ChoiceWrap<int>(
                  options: const [10, 20, 30, 50, 75],
                  selected: _marks,
                  label: (m) => s.n(m),
                  id: (m) => 'marks-$m',
                  onPick: (m) => setState(() => _marks = m),
                ),
              SectionTitle(s.chooseUnits),
              AsyncView<(List<CurriculumTopic>, List<BankQuestion>)>(
                key: ValueKey('$_quiz $_grade $_subject'),
                load: () => (
                  backend.topics(_grade, _subject.$2),
                  backend.questionBank(_grade, _subject.$2, quiz: _quiz),
                ).wait,
                builder: (context, data) {
                  final (units, bank) = data;
                  final all = _without.isEmpty;
                  final none = _without.length == units.length;
                  final available =
                      totalMarks([for (final q in bank) if (!_without.contains(q.unit)) q]);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _UnitBox(
                        key: const Key('all-units'),
                        title: s.allUnits,
                        value: all,
                        onChanged: () => setState(() {
                          _without.clear();
                          if (all) _without.addAll(units.map((u) => u.number));
                        }),
                      ),
                      for (final u in units)
                        _UnitBox(
                          key: Key('unit-${u.number}'),
                          title: '${s.n(u.number)}. ${s.ne ? u.titleNe : u.title}',
                          value: !_without.contains(u.number),
                          onChanged: () => setState(() {
                            if (!_without.remove(u.number)) _without.add(u.number);
                          }),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        none
                            ? s.chooseOneUnit
                            : _quiz
                            ? s.questionsAvailable(available)
                            : s.marksAvailable(available),
                        key: const Key('available'),
                        style: const TextStyle(fontSize: 15, height: 1.4, color: AppColors.muted),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        key: const Key('make-paper'),
                        onPressed: none ? null : () => _make(bank),
                        child: Text(_quiz ? s.makeQuiz : s.makePaper),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitBox extends StatelessWidget {
  const _UnitBox({super.key, required this.title, required this.value, required this.onChanged});

  final String title;
  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        title: Text(title, style: const TextStyle(fontSize: 16, height: 1.35)),
        value: value,
        onChanged: (_) => onChanged(),
      );
}
