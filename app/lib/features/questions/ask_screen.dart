import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class AskScreen extends StatelessWidget {
  const AskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.askTeacher),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<List<SubjectTeacher>>(
            load: AppScope.read(context).backend.myTeachers,
            builder: (context, teachers) => teachers.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Notice(s.unassigned),
                  )
                : _AskForm(teachers),
          ),
        ),
      ),
    );
  }
}

class _AskForm extends StatefulWidget {
  const _AskForm(this.teachers);

  final List<SubjectTeacher> teachers;

  @override
  State<_AskForm> createState() => _AskFormState();
}

class _AskFormState extends State<_AskForm> {
  final _text = TextEditingController();
  late SubjectTeacher _teacher = widget.teachers.first;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(S s) async {
    if (_busy) return;
    final problem = hasMobileNumber(_text.text)
        ? s.noPhoneNumbers
        : _text.text.trim().length < 5
            ? s.tooShort
            : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.askQuestion(_teacher, _text.text);
      if (mounted) Navigator.of(context).pop();
      app.dataChanged();
    } on BackendException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error =
            e.error == BackendError.phoneNumber ? s.noPhoneNumbers : s.noConnection;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(s.whichTeacher),
        ChoiceWrap<SubjectTeacher>(
          options: widget.teachers,
          selected: _teacher,
          label: (t) => s.ne
              ? '${t.taughtClass.subjectNe}, ${t.nameNe}'
              : '${t.taughtClass.subject}, ${t.name}',
          id: (t) => 'teacher-${t.taughtClass.subject}',
          onPick: (t) => setState(() => _teacher = t),
        ),
        const SizedBox(height: 20),
        AppField(
            key: const Key('question-text'),
            label: s.yourQuestion,
            controller: _text,
            multiline: true,
            lines: 5),
        Notice(s.questionPrivacy),
        const SizedBox(height: 16),
        if (_error != null) ...[ErrorText(_error!), const SizedBox(height: 12)],
        FilledButton(
          key: const Key('send-question'),
          onPressed: _busy ? null : () => _send(s),
          child: Text(s.sendQuestion),
        ),
      ],
    );
  }
}
