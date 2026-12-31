import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'results_list.dart';

/// Where the school office opens the marksheet of any of its students.
class SchoolResultsScreen extends StatefulWidget {
  const SchoolResultsScreen({super.key});

  @override
  State<SchoolResultsScreen> createState() => _SchoolResultsScreenState();
}

class _SchoolResultsScreenState extends State<SchoolResultsScreen> {
  (int, String)? _class;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.marksheets),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: AsyncView<List<Learner>>(
            load: AppScope.read(context).backend.schoolStudents,
            builder: (context, students) {
              if (students.isEmpty) return Notice(s.noStudents);
              final classes = {for (final st in students) (st.grade, st.section)}.toList()
                ..sort((a, b) =>
                    a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
              final chosen = _class ?? classes.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(s.chooseClass),
                  ChoiceWrap<(int, String)>(
                    options: classes,
                    selected: chosen,
                    label: (c) => s.className(c.$1, c.$2),
                    id: (c) => 'sheets-${c.$1}${c.$2}',
                    onPick: (c) => setState(() => _class = c),
                  ),
                  SectionTitle(s.students),
                  for (final st in students)
                    if ((st.grade, st.section) == chosen)
                      InfoRow(
                        key: Key('open-${st.id}'),
                        title: s.ne ? st.nameNe : st.name,
                        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => ResultsScreen(
                                title: s.ne ? st.nameNe : st.name,
                                studentId: st.id,
                                name: st.name,
                                nameNe: st.nameNe))),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
