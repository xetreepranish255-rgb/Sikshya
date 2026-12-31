import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/curriculum.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

/// Where the school office decides which subjects each class has.
class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  int _grade = curriculumGrades.first;
  bool _busy = false;

  Future<void> _remove(SchoolSubject subject) async {
    if (_busy) return;
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    final messenger = ScaffoldMessenger.of(context);
    final name = s.ne ? subject.nameNe : subject.name;
    if (!await askFirst(context, question: s.removeSubjectQuestion(name), yes: s.delete)) return;
    _busy = true;
    try {
      await app.backend.removeSubject(subject.id);
      app.dataChanged();
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(e.error == BackendError.hasMarks ? s.subjectHasMarks : s.noConnection)));
    }
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: appBar(s.subjects),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.chooseClass),
              ChoiceWrap<int>(
                options: curriculumGrades,
                selected: _grade,
                label: (g) => s.className(g, '').trim(),
                id: (g) => 'subjects-$g',
                onPick: (g) => setState(() => _grade = g),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('add-subject'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => _NewSubjectScreen(grade: _grade))),
                child: Text(s.addSubject),
              ),
              const SizedBox(height: 8),
              AsyncView<List<SchoolSubject>>(
                key: ValueKey('$_grade ${app.dataVersion}'),
                load: () => app.backend.subjects(_grade),
                builder: (context, list) => Column(
                  children: [
                    for (final subject in list)
                      InfoRow(
                        title: s.ne ? subject.nameNe : subject.name,
                        detail: [
                          s.creditHoursOf(subject.creditHours),
                          if (subject.optional) s.optional,
                        ].join(', '),
                        trailing: IconButton(
                          key: Key('remove-${subject.id}'),
                          tooltip: s.delete,
                          icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                          onPressed: () => _remove(subject),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewSubjectScreen extends StatefulWidget {
  const _NewSubjectScreen({required this.grade});

  final int grade;

  @override
  State<_NewSubjectScreen> createState() => _NewSubjectScreenState();
}

class _NewSubjectScreenState extends State<_NewSubjectScreen> {
  final _form = GlobalKey<FormState>();
  final _nameNe = TextEditingController();
  final _name = TextEditingController();
  final _credit = TextEditingController(text: '4');
  bool _optional = false;
  String? _teacherId;
  bool _busy = false;
  BackendError? _error;

  @override
  void dispose() {
    _nameNe.dispose();
    _name.dispose();
    _credit.dispose();
    super.dispose();
  }

  static int? _number(String text) => int.tryParse(toAsciiDigits(text.trim()));

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.addSubject(
        SchoolSubject(
          id: '',
          grade: widget.grade,
          name: _name.text.trim(),
          nameNe: _nameNe.text.trim(),
          creditHours: _number(_credit.text)!,
          optional: _optional,
        ),
        teacherId: _teacherId,
      );
      if (mounted) Navigator.of(context).pop();
      app.dataChanged();
    } on BackendException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String? check(String v) => v.isEmpty
        ? s.needed
        : v.length > SchoolSubject.longestName
            ? s.tooLong(SchoolSubject.longestName)
            : null;
    return Scaffold(
      appBar: appBar('${s.addSubject}, ${s.className(widget.grade, '').trim()}'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppField(
                    key: const Key('subject-ne'),
                    label: s.subjectInNepali,
                    controller: _nameNe,
                    validator: check),
                AppField(
                    key: const Key('subject-en'),
                    label: s.subjectInEnglish,
                    controller: _name,
                    validator: check),
                AppField(
                  key: const Key('subject-credit'),
                  label: s.creditHour,
                  controller: _credit,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = _number(v);
                    return n == null || n < 1 || n > SchoolSubject.mostCreditHours
                        ? s.numberBetween(1, SchoolSubject.mostCreditHours)
                        : null;
                  },
                ),
                SwitchListTile(
                  key: const Key('subject-optional'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.optional, style: const TextStyle(fontSize: 16)),
                  subtitle: Text(s.optionalDetail),
                  value: _optional,
                  onChanged: (on) => setState(() => _optional = on),
                ),
                SectionTitle(s.whoTeaches),
                AsyncView<List<Person>>(
                  load: AppScope.read(context).backend.teachers,
                  builder: (context, teachers) => ChoiceWrap<Person?>(
                    options: [null, ...teachers],
                    selected: teachers.where((t) => t.id == _teacherId).firstOrNull,
                    label: (t) => t == null
                        ? s.decideLater
                        : s.ne
                            ? t.nameNe
                            : t.name,
                    id: (t) => 'teaches-${t?.id ?? 'nobody'}',
                    onPick: (t) => setState(() => _teacherId = t?.id),
                  ),
                ),
                const SizedBox(height: 20),
                if (_error != null) ...[
                  ErrorText(_error == BackendError.duplicateSubject
                      ? s.subjectExists
                      : s.noConnection),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  key: const Key('save-subject'),
                  onPressed: _busy ? null : _save,
                  child: Text(s.save),
                ),
                const SizedBox(height: 12),
                Notice(s.newSubjectNote),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
