import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class _StepFields {
  _StepFields(PlanStep step)
      : label = TextEditingController(text: step.label),
        title = TextEditingController(text: step.title),
        detail = TextEditingController(text: step.detail);

  final TextEditingController label;
  final TextEditingController title;
  final TextEditingController detail;

  List<TextEditingController> get all => [label, title, detail];
}

class EditPlanScreen extends StatefulWidget {
  const EditPlanScreen({super.key, required this.plan});

  final LessonPlan plan;

  @override
  State<EditPlanScreen> createState() => _EditPlanScreenState();
}

class _EditPlanScreenState extends State<EditPlanScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.plan.title);
  late final _outcomes = TextEditingController(text: widget.plan.outcomes);
  late final _materials = TextEditingController(text: widget.plan.materials);
  late final _safety = TextEditingController(text: widget.plan.safety);
  late final _assessment = TextEditingController(text: widget.plan.assessment);
  late final List<_StepFields> _steps = [
    for (final step in widget.plan.steps) _StepFields(step),
  ];
  final List<_StepFields> _removed = [];
  bool _changed = false;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    for (final c in [
      _title, _outcomes, _materials, _safety, _assessment, //
      for (final s in [..._steps, ..._removed]) ...s.all,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markChanged() {
    if (!_changed) setState(() => _changed = true);
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final app = AppScope.read(context);
    try {
      await app.backend.savePlan(widget.plan.copyWith(
        title: _title.text.trim(),
        outcomes: _outcomes.text.trim(),
        materials: _materials.text.trim(),
        safety: _safety.text.trim(),
        assessment: _assessment.text.trim(),
        steps: [
          for (final s in _steps)
            PlanStep(
              label: s.label.text.trim(),
              title: s.title.text.trim(),
              detail: s.detail.text.trim(),
            ),
        ],
      ));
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

  Future<void> _askToLeave() async {
    final navigator = Navigator.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = S.of(context);
        return AlertDialog(
          content: Text(s.discardQuestion),
          actions: [
            TextButton(
                key: const Key('keep-editing'),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.cancel)),
            TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(s.discard)),
          ],
        );
      },
    );
    if (leave == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String? needed(String v) => v.isEmpty ? s.needed : null;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.sky,
          surfaceTintColor: Colors.transparent,
          title: Text(s.edit,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Form(
              key: _form,
              onChanged: _markChanged,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppField(
                      key: const Key('plan-title'),
                      label: s.planTitle,
                      controller: _title,
                      validator: needed),
                  AppField(label: s.outcomes, controller: _outcomes, multiline: true),
                  AppField(label: s.materials, controller: _materials, multiline: true),
                  AppField(label: s.safety, controller: _safety, multiline: true),
                  SectionTitle(s.lessonSteps),
                  const SizedBox(height: 8),
                  for (final step in _steps) _stepFields(s, step, needed),
                  OutlinedButton.icon(
                    key: const Key('add-step'),
                    onPressed: () => setState(() {
                      _changed = true;
                      _steps.add(_StepFields(
                          const PlanStep(label: '', title: '', detail: '')));
                    }),
                    icon: const Icon(Icons.add),
                    label: Text(s.addStep),
                  ),
                  const SizedBox(height: 24),
                  AppField(
                      label: s.assessment, controller: _assessment, multiline: true),
                  if (_failed) ...[
                    ErrorText(s.noConnection),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    key: const Key('save-plan'),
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

  Widget _stepFields(S s, _StepFields step, String? Function(String) needed) =>
      Padding(
        key: ObjectKey(step),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: AppField(label: s.stepTime, controller: step.label)),
                IconButton(
                  tooltip: s.removeStep,
                  onPressed: () => setState(() {
                    _changed = true;
                    _steps.remove(step);
                    _removed.add(step);
                  }),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            AppField(label: s.stepTitle, controller: step.title, validator: needed),
            AppField(label: s.stepDetail, controller: step.detail, multiline: true),
          ],
        ),
      );
}
