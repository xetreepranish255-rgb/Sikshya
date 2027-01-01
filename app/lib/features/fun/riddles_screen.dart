import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/riddles.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// Gaukhane katha: one riddle at a time. Whoever cannot answer "gives a
/// village", as in the traditional game, and then hears the answer.
class RiddlesScreen extends StatefulWidget {
  const RiddlesScreen({super.key});

  @override
  State<RiddlesScreen> createState() => _RiddlesScreenState();
}

class _RiddlesScreenState extends State<RiddlesScreen> {
  late List<((String, String), (String, String))> _order = [...riddles]..shuffle();
  int _index = 0;
  bool _shown = false;
  int _solved = 0;
  int _villages = 0;

  void _next({required bool solved}) => setState(() {
        solved ? _solved++ : _villages++;
        _shown = false;
        _index++;
      });

  void _again() => setState(() {
        _order = [...riddles]..shuffle();
        _index = _solved = _villages = 0;
      });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String text((String, String) t) => s.ne ? t.$1 : t.$2;
    final done = _index == _order.length;
    return Scaffold(
      appBar: appBar(s.riddles),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.riddleScore(_solved, _villages),
                  key: const Key('riddle-score'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              if (done) ...[
                Notice(s.riddlesDone, color: AppColors.tint),
                const SizedBox(height: 14),
                FilledButton(
                    key: const Key('again'), onPressed: _again, child: Text(s.playAgain)),
              ] else ...[
                SoftCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(s.questionOf(_index + 1, _order.length),
                          style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                      const SizedBox(height: 10),
                      Text(text(_order[_index].$1),
                          key: const Key('riddle'),
                          style: const TextStyle(
                              fontSize: 21, height: 1.55, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (!_shown)
                  FilledButton(
                    key: const Key('show-answer'),
                    onPressed: () => setState(() => _shown = true),
                    child: Text(s.seeAnswer),
                  )
                else ...[
                  Container(
                    key: const Key('riddle-answer'),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: AppColors.tint, borderRadius: BorderRadius.circular(18)),
                    child: Text(text(_order[_index].$2),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('solved'),
                    onPressed: () => _next(solved: true),
                    child: Text(s.iKnewIt),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('give-village'),
                    onPressed: () => _next(solved: false),
                    child: Text(s.giveVillage),
                  ),
                ],
                const SizedBox(height: 16),
                Notice(s.riddlesNote),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
