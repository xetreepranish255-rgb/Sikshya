import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'unit_notes_screen.dart';

/// The units a teacher teaches. Each opens its notes and answers.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.teachingNotes),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<List<TaughtClass>>(
            load: AppScope.read(context).backend.taughtClasses,
            builder: (context, classes) {
              // Two sections of one grade share the same notes.
              final byGrade = {for (final c in classes) (c.grade, c.subject): c};
              return _UnitList(byGrade.values.toList()
                ..sort((a, b) => a.grade.compareTo(b.grade)));
            },
          ),
        ),
      ),
    );
  }
}

class _UnitList extends StatefulWidget {
  const _UnitList(this.classes);

  final List<TaughtClass> classes;

  @override
  State<_UnitList> createState() => _UnitListState();
}

class _UnitListState extends State<_UnitList> {
  late TaughtClass _class =
      widget.classes.firstWhere((c) => c.grade == 9, orElse: () => widget.classes.first);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.read(context).backend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(s.teachersOnly),
        SectionTitle(s.chooseClass),
        ChoiceWrap<TaughtClass>(
          options: widget.classes,
          selected: _class,
          label: (c) => '${s.className(c.grade, '').trim()}, ${s.ne ? c.subjectNe : c.subject}',
          id: (c) => 'notes-${c.grade}',
          onPick: (c) => setState(() => _class = c),
        ),
        SectionTitle(s.chooseUnit),
        AsyncView<List<CurriculumTopic>>(
          key: ValueKey('${_class.grade} ${_class.subject}'),
          load: () => backend.topics(_class),
          builder: (context, units) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (units.isEmpty) Notice(s.noTopics),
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
    );
  }
}
