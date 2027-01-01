import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../attendance/attendance_card.dart';
import '../fun/fun_rows.dart';
import '../notices/notices_screen.dart';
import '../results/results_list.dart';
import 'home_header.dart';

/// A parent sees the results of their own children, one child at a time.
class ParentHome extends StatefulWidget {
  const ParentHome({super.key, required this.session});

  final Session session;

  @override
  State<ParentHome> createState() => _ParentHomeState();
}

class _ParentHomeState extends State<ParentHome> {
  /// The first child until another is chosen.
  String? _childId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: HomeHeader(session: widget.session),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.notices),
              const LatestNotice(),
              SectionTitle(s.myChildren),
              AsyncView<List<Learner>>(
                load: app.backend.myChildren,
                builder: (context, children) {
                  if (children.isEmpty) return Notice(s.noChildren);
                  final child = children.firstWhere((c) => c.id == _childId,
                      orElse: () => children.first);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ChoiceWrap<Learner>(
                        options: children,
                        selected: child,
                        label: (c) => '${s.ne ? c.nameNe : c.name}, '
                            '${s.className(c.grade, c.section)}',
                        id: (c) => 'child-${c.id}',
                        onPick: (c) => setState(() => _childId = c.id),
                      ),
                      SectionTitle(s.attendance),
                      AttendanceCard(studentId: child.id),
                      SectionTitle(s.resultsFor(s.ne ? child.nameNe : child.name)),
                      ResultsList(studentId: child.id, name: child.name, nameNe: child.nameNe),
                      const SizedBox(height: 4),
                      Notice(s.askTeacherAboutMarks),
                    ],
                  );
                },
              ),
              const FunRows(),
            ],
          ),
        ),
      ],
    );
  }
}
