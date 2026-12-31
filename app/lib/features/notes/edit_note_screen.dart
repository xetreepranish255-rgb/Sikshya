import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class EditNoteScreen extends StatefulWidget {
  const EditNoteScreen(
      {super.key, required this.unitId, required this.withQuestion, this.note});

  final String unitId;
  final bool withQuestion;

  /// Null when adding a new one.
  final OwnNote? note;

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _form = GlobalKey<FormState>();
  late final _question = TextEditingController(text: widget.note?.question ?? '');
  late final _text = TextEditingController(text: widget.note?.text ?? '');
  bool _busy = false;
  bool _failed = false;

  bool get _changed =>
      _question.text != (widget.note?.question ?? '') ||
      _text.text != (widget.note?.text ?? '');

  @override
  void initState() {
    super.initState();
    _question.addListener(_refresh);
    _text.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _question.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.saveNote(
        id: widget.note?.id,
        unitId: widget.unitId,
        question: _question.text,
        text: _text.text,
      );
      if (mounted) Navigator.of(context).pop();
      app.dataChanged();
    } on BackendException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String? needed(String v) => v.isEmpty ? s.needed : null;
    return PopScope(
      canPop: !_changed || _busy,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        final navigator = Navigator.of(context);
        if (await askFirst(context, question: s.discardQuestion, yes: s.discard)) {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: appBar(widget.note != null
            ? s.editNote
            : widget.withQuestion
                ? s.addQuestion
                : s.addNote),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.withQuestion)
                    AppField(
                        key: const Key('note-question'),
                        label: s.question,
                        controller: _question,
                        multiline: true,
                        validator: needed),
                  AppField(
                      key: const Key('note-text'),
                      label: widget.withQuestion ? s.answer : s.noteText,
                      controller: _text,
                      multiline: true,
                      lines: 6,
                      validator: needed),
                  if (_failed) ...[ErrorText(s.noConnection), const SizedBox(height: 12)],
                  FilledButton(
                    key: const Key('save-note'),
                    onPressed: _busy ? null : _save,
                    child: Text(s.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
