import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key, required this.questionId});

  final String questionId;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  final _reply = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  /// Returns true when [action] worked.
  Future<bool> _run(S s, Future<void> Function(Backend backend) action) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    String? error;
    try {
      await action(app.backend);
    } on BackendException catch (e) {
      error = e.error == BackendError.phoneNumber ? s.noPhoneNumbers : s.noConnection;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
    return error == null;
  }

  Future<void> _send(S s) async {
    final text = _reply.text;
    if (text.trim().isEmpty) return;
    if (hasMobileNumber(text)) {
      setState(() => _error = s.noPhoneNumbers);
      return;
    }
    final app = AppScope.read(context);
    if (await _run(s, (b) => b.replyToQuestion(widget.questionId, text))) {
      if (mounted) _reply.clear();
      app.dataChanged();
    }
  }

  Future<void> _report(S s) async {
    final app = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ReasonDialog(title: s.reportReason, yes: s.send),
    );
    if (reason == null || !mounted) return;
    if (await _run(s, (b) => b.reportQuestion(widget.questionId, reason))) {
      messenger.showSnackBar(SnackBar(content: Text(s.reportSent)));
      app.dataChanged();
    }
  }

  Future<void> _closeReport(S s) async {
    final app = AppScope.read(context);
    if (await _run(s, (b) => b.closeReport(widget.questionId))) app.dataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final role = app.session?.role;
    final takesPart = role == AppRole.student || role == AppRole.teacher;
    return Scaffold(
      appBar: appBar(s.questions, actions: [
        if (takesPart)
          IconButton(
            key: const Key('report'),
            tooltip: s.report,
            onPressed: _busy ? null : () => _report(s),
            icon: const Icon(Icons.flag_outlined),
          ),
      ]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AsyncView<Question>(
                key: ValueKey(app.dataVersion),
                load: () => app.backend.question(widget.questionId),
                builder: (context, q) => _conversation(s, q),
              ),
              const SizedBox(height: 20),
              if (takesPart) ...[
                AppField(
                    key: const Key('reply-text'),
                    label: s.writeReply,
                    controller: _reply,
                    multiline: true,
                    lines: 3),
                Text(s.supervised,
                    style: const TextStyle(
                        fontSize: 14, height: 1.4, color: AppColors.muted)),
                const SizedBox(height: 12),
              ],
              if (_error != null) ...[ErrorText(_error!), const SizedBox(height: 12)],
              if (takesPart)
                FilledButton(
                  key: const Key('send-reply'),
                  onPressed: _busy ? null : () => _send(s),
                  child: Text(s.send),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _conversation(S s, Question q) {
    final c = q.teacher.taughtClass;
    final student = s.ne ? q.studentNameNe : q.studentName;
    final teacher = s.ne ? q.teacher.nameNe : q.teacher.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${s.ne ? c.subjectNe : c.subject}, ${s.className(c.grade, c.section)}',
          style: const TextStyle(fontSize: 15, color: AppColors.muted),
        ),
        if (q.reportReason != null) ...[
          SectionTitle(s.reportReason),
          Notice(q.reportReason!, color: const Color(0xFFFCE6BD)),
          const SizedBox(height: 10),
          OutlinedButton(
            key: const Key('close-report'),
            onPressed: _busy ? null : () => _closeReport(s),
            child: Text(s.closeReport),
          ),
        ],
        for (final m in q.messages) _bubble(s, m, m.fromStudent ? student : teacher),
      ],
    );
  }

  Widget _bubble(S s, QuestionMessage m, String name) => Align(
        alignment: m.fromStudent ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: m.fromStudent ? AppColors.sky : AppColors.paleSky,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$name, ${s.shortDate(m.sentOn)}',
                  style: const TextStyle(fontSize: 14, color: AppColors.muted)),
              const SizedBox(height: 2),
              Text(m.text, style: const TextStyle(fontSize: 17, height: 1.5)),
            ],
          ),
        ),
      );
}
