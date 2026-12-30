import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class NewHomeworkScreen extends StatelessWidget {
  const NewHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.newHomework),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<List<TaughtClass>>(
            load: AppScope.read(context).backend.taughtClasses,
            builder: (context, classes) => _HomeworkForm(classes),
          ),
        ),
      ),
    );
  }
}

class _HomeworkForm extends StatefulWidget {
  const _HomeworkForm(this.classes);

  final List<TaughtClass> classes;

  @override
  State<_HomeworkForm> createState() => _HomeworkFormState();
}

class _HomeworkFormState extends State<_HomeworkForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _instructions = TextEditingController();
  late TaughtClass _class = widget.classes.first;
  late final List<DateTime> _days;
  late DateTime _dueOn;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final app = AppScope.read(context);
    final tomorrow = app.now.add(const Duration(days: 1));
    _days = teachingDays(tomorrow, app.session?.weeklyHolidays ?? const {}, 6);
    if (_days.isEmpty) _days.add(dayOf(tomorrow));
    _dueOn = _days.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.createHomework(
        taughtClass: _class,
        title: _title.text.trim(),
        instructions: _instructions.text.trim(),
        dueOn: _dueOn,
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
    String? enough(String v) => v.length < 3 ? s.tooShort : null;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(s.chooseClass),
          ChoiceWrap<TaughtClass>(
            options: widget.classes,
            selected: _class,
            label: (c) =>
                '${s.className(c.grade, c.section)}, ${s.ne ? c.subjectNe : c.subject}',
            id: (c) => 'class-${c.sectionId}',
            onPick: (c) => setState(() => _class = c),
          ),
          const SizedBox(height: 20),
          AppField(
              key: const Key('homework-title'),
              label: s.homeworkTitle,
              controller: _title,
              validator: enough),
          AppField(
              key: const Key('homework-instructions'),
              label: s.instructions,
              controller: _instructions,
              multiline: true,
              lines: 5,
              validator: enough),
          SectionTitle(s.dueWhen),
          ChoiceWrap<DateTime>(
            options: _days,
            selected: _dueOn,
            label: s.shortDate,
            id: (d) => 'due-${d.month}-${d.day}',
            onPick: (d) => setState(() => _dueOn = d),
          ),
          const SizedBox(height: 24),
          if (_failed) ...[ErrorText(s.noConnection), const SizedBox(height: 12)],
          FilledButton(
            key: const Key('give-homework'),
            onPressed: _busy ? null : _create,
            child: Text(s.giveHomework),
          ),
        ],
      ),
    );
  }
}
