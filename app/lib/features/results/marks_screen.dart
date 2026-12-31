import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// Where a teacher enters the marks of one test for one class.
class MarksScreen extends StatelessWidget {
  const MarksScreen({super.key, this.test});

  /// Null for a new test.
  final ClassTest? test;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final test = this.test;
    return Scaffold(
      appBar: appBar(test == null ? s.enterMarks : s.changeMarks),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: test != null
              ? _MarksForm([test.taughtClass], test)
              : AsyncView<List<TaughtClass>>(
                  load: AppScope.read(context).backend.taughtClasses,
                  builder: (context, classes) => classes.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 20), child: Notice(s.noTaughtClass))
                      : _MarksForm(classes, null),
                ),
        ),
      ),
    );
  }
}

class _MarksForm extends StatefulWidget {
  const _MarksForm(this.classes, this.test);

  final List<TaughtClass> classes;
  final ClassTest? test;

  @override
  State<_MarksForm> createState() => _MarksFormState();
}

class _MarksFormState extends State<_MarksForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.test?.title ?? '');
  late final _full = TextEditingController(text: '${widget.test?.fullMarks ?? 50}');
  late TaughtClass _class = widget.classes.first;
  late final List<DateTime> _days;
  late DateTime _heldOn;
  final _marks = <String, TextEditingController>{};
  final _absent = <String>{};

  /// A draft may have gaps. Published marks may not.
  bool _publishing = false;
  bool _busy = false;
  BackendError? _error;
  late ExamKind _exam = widget.test?.exam ?? ExamKind.firstTerminal;
  bool _incomplete = false;

  bool get _published => widget.test?.published ?? false;

  @override
  void initState() {
    super.initState();
    final today = dayOf(AppScope.read(context).now);
    final test = widget.test;
    _days = test != null
        ? [test.heldOn]
        : [for (var i = 0; i < 7; i++) today.subtract(Duration(days: i))];
    _heldOn = _days.first;
    for (final MapEntry(:key, :value) in (test?.marks ?? const {}).entries) {
      if (value == null) {
        _absent.add(key);
      } else {
        _field(key).text = markText(value);
      }
    }
  }

  TextEditingController _field(String studentId) =>
      _marks.putIfAbsent(studentId, TextEditingController.new);

  @override
  void dispose() {
    _title.dispose();
    _full.dispose();
    for (final c in _marks.values) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _number(String text) => double.tryParse(toAsciiDigits(text.trim()));
  int? get _fullMarks => int.tryParse(toAsciiDigits(_full.text.trim()));

  void _pickClass(TaughtClass c) => setState(() {
        _class = c;
        _absent.clear();
        for (final field in _marks.values) {
          field.clear();
        }
      });

  Future<void> _save(List<Person> students, {required bool publish}) async {
    if (_busy) return;
    _publishing = publish;
    final valid = _form.currentState!.validate();
    setState(() {
      _incomplete = !valid;
      _error = null;
    });
    if (!valid) return;
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    if (publish &&
        !_published &&
        !await askFirst(context, question: s.publishQuestion, yes: s.publish)) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await app.backend.saveTest(
        id: widget.test?.id,
        taughtClass: _class,
        exam: _exam,
        title: _exam == ExamKind.classTest ? _title.text : '',
        fullMarks: _fullMarks!,
        heldOn: _heldOn,
        marks: {
          for (final st in students)
            if (_absent.contains(st.id))
              st.id: null
            else if (_field(st.id).text.trim().isNotEmpty)
              st.id: _number(_field(st.id).text),
        },
        publish: publish,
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

  Future<void> _delete() async {
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    if (_busy || !await askFirst(context, question: s.deleteTestQuestion, yes: s.delete)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await app.backend.deleteTest(widget.test!.id);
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
            id: (c) => 'marks-class-${c.id}',
            onPick: _pickClass,
          ),
          SectionTitle(s.whichExam),
          ChoiceWrap<ExamKind>(
            options: widget.test == null ? ExamKind.values : [_exam],
            selected: _exam,
            label: s.exam,
            id: (e) => 'exam-${e.name}',
            onPick: (e) => setState(() => _exam = e),
          ),
          SectionTitle(s.testDay),
          ChoiceWrap<DateTime>(
            options: _days,
            selected: _heldOn,
            label: s.shortDate,
            id: (d) => 'held-${d.month}-${d.day}',
            onPick: (d) => setState(() => _heldOn = d),
          ),
          const SizedBox(height: 20),
          if (_exam == ExamKind.classTest)
            AppField(
              key: const Key('test-title'),
              label: s.testTitle,
              controller: _title,
              validator: (v) => v.isEmpty
                  ? s.needed
                  : v.length > ClassTest.longestTitle
                      ? s.tooLong(ClassTest.longestTitle)
                      : null),
          AppField(
              key: const Key('full-marks'),
              label: s.fullMarks,
              controller: _full,
              keyboardType: TextInputType.number,
              validator: (_) {
                final full = _fullMarks;
                return full == null || full < 1 || full > ClassTest.highestFullMarks
                    ? s.numberBetween(1, ClassTest.highestFullMarks)
                    : null;
              }),
          SectionTitle(s.students),
          if (_class.optional) ...[Notice(s.optionalMarks), const SizedBox(height: 12)],
          AsyncView<List<Person>>(
            key: ValueKey(_class.id),
            load: () => AppScope.read(context).backend.studentsIn(_class.sectionId),
            builder: (context, students) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final st in students) _row(s, st),
                const SizedBox(height: 8),
                if (_error != null) ...[
                  ErrorText(
                      _error == BackendError.duplicateExam ? s.examExists : s.noConnection),
                  const SizedBox(height: 12),
                ],
                if (_incomplete) ...[ErrorText(s.checkMarks), const SizedBox(height: 12)],
                FilledButton(
                  key: const Key('publish-marks'),
                  onPressed: _busy ? null : () => _save(students, publish: true),
                  child: Text(_published ? s.save : s.publishMarks),
                ),
                if (!_published) ...[
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('save-marks'),
                    onPressed: _busy ? null : () => _save(students, publish: false),
                    child: Text(s.saveForLater),
                  ),
                ],
                if (widget.test != null) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    key: const Key('delete-test'),
                    onPressed: _busy ? null : _delete,
                    child: Text(s.delete),
                  ),
                ],
                const SizedBox(height: 12),
                Notice(s.marksNote),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(S s, Person st) {
    final absent = _absent.contains(st.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s.ne ? st.nameNe : st.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                FilterChip(
                  key: Key('absent-${st.id}'),
                  label: Text(s.absent),
                  selected: absent,
                  onSelected: (on) => setState(
                      () => on ? _absent.add(st.id) : _absent.remove(st.id)),
                ),
              ],
            ),
            if (!absent) ...[
              const SizedBox(height: 10),
              AppField(
                key: Key('mark-${st.id}'),
                label: s.marksGot,
                controller: _field(st.id),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v.isEmpty) return _publishing && !_class.optional ? s.needed : null;
                  final mark = _number(v);
                  final full = _fullMarks ?? ClassTest.highestFullMarks;
                  // One digit after the point at most, such as 33.5.
                  final tidy = RegExp(r'^\d+(\.\d)?$').hasMatch(toAsciiDigits(v));
                  return !tidy || mark == null || mark > full
                      ? s.numberBetween(0, full)
                      : null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
