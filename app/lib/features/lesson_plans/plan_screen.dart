import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'edit_plan_screen.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, required this.planId});

  final String planId;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  bool _busy = false;

  /// Returns true when [action] worked.
  Future<bool> _run(Future<void> Function(Backend backend) action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final app = AppScope.read(context);
    var worked = true;
    try {
      await action(app.backend);
    } on BackendException {
      worked = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S(app.isNepali).noConnection)));
      }
    }
    if (mounted) setState(() => _busy = false);
    return worked;
  }

  Future<void> _approve() async {
    final app = AppScope.read(context);
    if (await _run((b) => b.approvePlan(widget.planId))) app.dataChanged();
  }

  Future<void> _delete() async {
    final app = AppScope.read(context);
    final navigator = Navigator.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = S.of(context);
        return AlertDialog(
          content: Text(s.deletePlanQuestion),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.cancel)),
            TextButton(
                key: const Key('confirm-delete'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(s.delete)),
          ],
        );
      },
    );
    if (sure != true || !mounted) return;
    if (await _run((b) => b.deletePlan(widget.planId))) {
      // Leave first, so this screen does not look for the deleted plan.
      if (mounted) navigator.pop();
      app.dataChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.sky,
        surfaceTintColor: Colors.transparent,
        title: Text(s.plans,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            key: const Key('delete-plan'),
            tooltip: s.delete,
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<LessonPlan>(
            key: ValueKey(app.dataVersion),
            load: () => app.backend.lessonPlan(widget.planId),
            builder: (context, plan) => _content(s, plan),
          ),
        ),
      ),
    );
  }

  Widget _content(S s, LessonPlan p) {
    const body = TextStyle(fontSize: 16, height: 1.5);
    final c = p.taughtClass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(
          p.approved ? s.approvedNotice : s.draftNotice,
          color: p.approved ? AppColors.mint : const Color(0xFFFCE6BD),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(p.title,
              style: const TextStyle(
                  fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 4),
        Text(
          '${s.planKind(p.kind)}, ${s.ne ? c.subjectNe : c.subject}, '
          '${s.className(c.grade, c.section)}\n${s.planDates(p)}',
          style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.muted),
        ),
        for (final (title, text) in [
          (s.outcomes, p.outcomes),
          (s.materials, p.materials),
          (s.safety, p.safety),
        ])
          if (text.isNotEmpty) ...[SectionTitle(title), Text(text, style: body)],
        SectionTitle(s.lessonSteps),
        for (final step in p.steps)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.label.isNotEmpty) Tag(step.label),
                const SizedBox(height: 4),
                Text(step.title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                if (step.detail.isNotEmpty) Text(step.detail, style: body),
              ],
            ),
          ),
        if (p.assessment.isNotEmpty) ...[
          SectionTitle(s.assessment),
          Text(p.assessment, style: body),
        ],
        const SizedBox(height: 24),
        if (!p.approved) ...[
          FilledButton(
            key: const Key('approve-plan'),
            onPressed: _busy ? null : _approve,
            child: Text(s.approvePlan),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton(
          key: const Key('edit-plan'),
          onPressed: _busy
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => EditPlanScreen(plan: p)),
                  ),
          child: Text(s.edit),
        ),
      ],
    );
  }
}
