import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'new_plan_screen.dart';
import 'plan_screen.dart';

class PlansTab extends StatelessWidget {
  const PlansTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: appBar(s.plans),
      body: ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                key: const Key('new-plan'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const NewPlanScreen()),
                ),
                icon: const Icon(Icons.add),
                label: Text(s.newPlan),
              ),
              AsyncView<List<LessonPlan>>(
                key: ValueKey(app.dataVersion),
                load: app.backend.lessonPlans,
                builder: (context, plans) {
                  final drafts = plans.where((p) => !p.approved).toList();
                  final approved = plans.where((p) => p.approved).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (plans.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Notice(s.noPlans),
                        ),
                      if (drafts.isNotEmpty) SectionTitle(s.drafts),
                      for (final p in drafts) _row(context, s, p),
                      if (approved.isNotEmpty) SectionTitle(s.approvedPlans),
                      for (final p in approved) _row(context, s, p),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    ));
  }

  Widget _row(BuildContext context, S s, LessonPlan p) => InfoRow(
        key: Key(p.id),
        title: p.title,
        detail: '${s.className(p.taughtClass.grade, p.taughtClass.section)}, '
            '${s.ne ? p.taughtClass.subjectNe : p.taughtClass.subject}, ${s.planDates(p)}',
        trailing: Tag(
          s.planKind(p.kind),
          color: p.approved ? AppColors.mint : AppColors.marigold,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => PlanScreen(planId: p.id)),
        ),
      );
}
