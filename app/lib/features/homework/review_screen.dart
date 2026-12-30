import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.homework, required this.submission});

  final Homework homework;
  final Submission submission;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final _feedback = TextEditingController(text: widget.submission.feedback);
  late ReviewResult? _result =
      widget.submission.waiting ? null : widget.submission.result;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _send(S s) async {
    if (_busy) return;
    final result = _result;
    final feedback = _feedback.text.trim();
    final problem = result == null
        ? s.chooseResult
        : result == ReviewResult.redo && feedback.isEmpty
            ? s.redoNeedsFeedback
            : null;
    if (result == null || problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.reviewSubmission(widget.submission.id, result, feedback);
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

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final x = widget.submission;
    final late = x.isLate(widget.homework);
    return Scaffold(
      appBar: appBar(s.homeworkToReview),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow(
                title: s.ne ? x.studentNameNe : x.studentName,
                detail: widget.homework.title,
                trailing: Tag(late ? s.late : s.onTime,
                    color: late ? AppColors.marigold : AppColors.mint),
              ),
              const SizedBox(height: 10),
              Text(widget.homework.instructions,
                  style: const TextStyle(
                      fontSize: 15, height: 1.45, color: AppColors.muted)),
              SectionTitle(s.studentAnswer),
              Notice(x.answer),
              SectionTitle(s.howWasIt),
              ChoiceWrap<ReviewResult>(
                options: ReviewResult.values,
                selected: _result,
                label: s.result,
                id: (r) => 'result-${r.name}',
                onPick: (r) => setState(() {
                  _result = r;
                  _error = null;
                }),
              ),
              const SizedBox(height: 20),
              AppField(
                  key: const Key('feedback'),
                  label: s.feedback,
                  controller: _feedback,
                  multiline: true,
                  lines: 4),
              if (_error != null) ...[ErrorText(_error!), const SizedBox(height: 12)],
              FilledButton(
                key: const Key('send-feedback'),
                onPressed: _busy ? null : () => _send(s),
                child: Text(s.sendFeedback),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
