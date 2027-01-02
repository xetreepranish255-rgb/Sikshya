import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/curriculum.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'unit_notes_screen.dart';

/// Every official unit, by class and subject. Each opens its notes and answers.
/// Teachers can read notes of subjects they do not teach, for example to cover
/// for a colleague.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  int _grade = 9;
  (String, String) _subject = curriculumSubjects.first;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.read(context).backend;
    return Scaffold(
      appBar: appBar(s.teachingNotes),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Notice(s.teachersOnly),
              SectionTitle(s.chooseClass),
              ChoiceWrap<int>(
                options: curriculumGrades,
                selected: _grade,
                label: (g) => s.className(g, '').trim(),
                id: (g) => 'notes-$g',
                onPick: (g) => setState(() {
                  _grade = g;
                  if (!subjectsOf(g).contains(_subject)) _subject = curriculumSubjects.first;
                }),
              ),
              SectionTitle(s.chooseSubject),
              ChoiceWrap<(String, String)>(
                options: subjectsOf(_grade),
                selected: _subject,
                label: (t) => s.ne ? t.$1 : t.$2,
                id: (t) => 'notes-${t.$2}',
                onPick: (t) => setState(() => _subject = t),
              ),
              SectionTitle(s.chooseUnit),
              AsyncView<List<CurriculumTopic>>(
                key: ValueKey('$_grade $_subject'),
                load: () => backend.topics(_grade, _subject.$2),
                builder: (context, units) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final u in units)
                      InfoRow(
                        key: Key('unit-${u.id}'),
                        title: '${s.n(u.number)}. ${s.ne ? u.titleNe : u.title}',
                        detail: s.hours(u.hours),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => UnitNotesScreen(unit: u)),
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
