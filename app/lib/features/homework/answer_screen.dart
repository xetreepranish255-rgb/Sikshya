import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'homework_detail_screen.dart';

class AnswerScreen extends StatefulWidget {
  const AnswerScreen({super.key, required this.item});

  final StudentHomework item;

  @override
  State<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends State<AnswerScreen> {
  late final _answer =
      TextEditingController(text: widget.item.submission?.answer ?? '');
  late final String _original = _answer.text;
  bool _changed = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _answer.addListener(_watch);
  }

  void _watch() {
    final changed = _answer.text != _original;
    if (changed != _changed) setState(() => _changed = changed);
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _save(S s, {required bool submit}) async {
    if (_busy) return;
    if (submit && _answer.text.trim().isEmpty) {
      setState(() => _error = s.writeAnswerFirst);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      await app.backend
          .saveAnswer(widget.item.homework.id, _answer.text, submit: submit);
      if (mounted) Navigator.of(context).pop();
      app.dataChanged();
    } on BackendException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = s.noConnection;
      });
    }
  }

  Future<void> _askToLeave() async {
    final navigator = Navigator.of(context);
    final s = S(AppScope.read(context).isNepali);
    final leave =
        await askFirst(context, question: s.discardQuestion, yes: s.discard);
    if (leave && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final h = widget.item.homework;
    final x = widget.item.submission;
    final finished = x?.finished ?? false;
    final waiting = x?.waiting ?? false;
    final subject = s.ne ? h.taughtClass.subjectNe : h.taughtClass.subject;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Scaffold(
        appBar: appBar(s.homework),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(h.title,
                      style: const TextStyle(
                          fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
                ),
                Text('$subject, ${s.dueDate(h.dueOn)}',
                    style: const TextStyle(
                        fontSize: 15, height: 1.5, color: AppColors.muted)),
                const SizedBox(height: 10),
                Text(h.instructions, style: const TextStyle(fontSize: 17, height: 1.5)),
                if (x?.result != null) ...[
                  SectionTitle(s.teacherFeedback),
                  Align(alignment: Alignment.centerLeft, child: ResultTag(x!.result!)),
                  if (x.feedback.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Notice(x.feedback),
                  ],
                ],
                if (finished) ...[
                  SectionTitle(s.yourAnswer),
                  Text(x!.answer, style: const TextStyle(fontSize: 17, height: 1.5)),
                ] else ...[
                  const SizedBox(height: 20),
                  if (waiting) ...[
                    Notice(s.canStillChange, color: AppColors.mint),
                    const SizedBox(height: 20),
                  ],
                  AppField(
                      key: const Key('answer'),
                      label: s.yourAnswer,
                      controller: _answer,
                      multiline: true,
                      lines: 7),
                  if (_error != null) ...[
                    ErrorText(_error!),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    key: const Key('hand-in'),
                    onPressed: _busy ? null : () => _save(s, submit: true),
                    child: Text(x?.submitted ?? false ? s.handInAgain : s.handIn),
                  ),
                  if (!waiting) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      key: const Key('save-for-later'),
                      onPressed: _busy ? null : () => _save(s, submit: false),
                      child: Text(s.saveForLater),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
