import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/curriculum.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'plan_screen.dart';

class NewPlanScreen extends StatelessWidget {
  const NewPlanScreen({super.key, this.sectionId, this.kind = PlanKind.daily});

  /// Chosen in advance when the teacher taps a class on the home screen.
  final String? sectionId;
  final PlanKind kind;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.newPlan),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<List<TaughtClass>>(
            // Plans are built from official units, which a school's own subject lacks.
            load: () async => [
              for (final c in await AppScope.read(context).backend.taughtClasses())
                if (curriculumFor(c.grade, c.subject).isNotEmpty) c,
            ],
            builder: (context, classes) =>
                _PlanForm(classes: classes, sectionId: sectionId, kind: kind),
          ),
        ),
      ),
    );
  }
}

class _PlanForm extends StatefulWidget {
  const _PlanForm({required this.classes, required this.kind, this.sectionId});

  final List<TaughtClass> classes;
  final String? sectionId;
  final PlanKind kind;

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  late TaughtClass _class = widget.classes.firstWhere(
    (c) => c.sectionId == widget.sectionId,
    orElse: () => widget.classes.firstOrNull ?? _anyClass(5, curriculumSubjects.first),
  );

  /// A class the teacher does not have in the timetable, for planning ahead or
  /// covering for a colleague. It has no section.
  static TaughtClass _anyClass(int grade, (String, String) subject) => TaughtClass(
        sectionId: 'grade-$grade',
        grade: grade,
        section: '',
        subject: subject.$2,
        subjectNe: subject.$1,
      );

  void _pick(TaughtClass c) {
    if (c.grade != _class.grade || c.subject != _class.subject) {
      _topicId = null;
      _part = 0;
    }
    _class = c;
  }
  late final List<DateTime> _days;
  late DateTime _day;
  late PlanKind _kind = widget.kind;
  String? _topicId;
  int _part = 0;
  int _minutes = 45;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final app = AppScope.read(context);
    _days = teachingDays(app.now, app.session?.weeklyHolidays ?? const {}, 6);
    if (_days.isEmpty) _days.add(dayOf(app.now));
    _day = _days.first;
  }

  Future<void> _create(S s) async {
    if (_busy) return;
    if (_kind != PlanKind.annual && _topicId == null) {
      setState(() => _error = s.chooseTopicFirst);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      final plan = await app.backend.draftPlan(PlanRequest(
        taughtClass: _class,
        topicId: _topicId,
        part: _part,
        kind: _kind,
        startsOn: _day,
        minutes: _minutes,
        nepali: s.ne,
      ));
      app.dataChanged();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PlanScreen(planId: plan.id)),
      );
    } on BackendException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = s.noConnection;
      });
    }
  }

  Widget _choices<T>({
    required List<T> options,
    required T? selected,
    required String Function(T) label,
    required String Function(T) id,
    required void Function(T) onPick,
  }) =>
      ChoiceWrap<T>(
        options: options,
        selected: selected,
        label: label,
        id: id,
        onPick: (option) => setState(() {
          _error = null;
          onPick(option);
        }),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.of(context).backend;
    final other = _class.section.isEmpty;
    final subject = (_class.subjectNe, _class.subject);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(s.officialTopics(curriculumEdition(_class.grade))),
        if (_class.subject == 'Social Studies') ...[
          const SizedBox(height: 10),
          Notice(s.newSocialCurriculum),
        ],
        SectionTitle(s.chooseClass),
        _choices<TaughtClass?>(
          options: [...widget.classes, null],
          selected: other ? null : _class,
          label: (c) => c == null
              ? s.otherClass
              : '${s.className(c.grade, c.section)}, ${s.ne ? c.subjectNe : c.subject}',
          id: (c) => 'class-${c?.sectionId ?? 'other'}',
          onPick: (c) => _pick(c ?? _anyClass(5, curriculumSubjects.first)),
        ),
        if (other) ...[
          const SizedBox(height: 14),
          _choices<int>(
            options: curriculumGrades,
            selected: _class.grade,
            label: (g) => s.className(g, ''),
            id: (g) => 'plan-grade-$g',
            onPick: (g) => _pick(_anyClass(
                g, subjectsOf(g).contains(subject) ? subject : curriculumSubjects.first)),
          ),
          SectionTitle(s.chooseSubject),
          _choices<(String, String)>(
            options: subjectsOf(_class.grade),
            selected: subject,
            label: (t) => s.ne ? t.$1 : t.$2,
            id: (t) => 'plan-${t.$2}',
            onPick: (t) => _pick(_anyClass(_class.grade, t)),
          ),
        ],
        SectionTitle(s.choosePlanKind),
        _choices<PlanKind>(
          options: PlanKind.values,
          selected: _kind,
          label: s.planKind,
          id: (k) => 'kind-${k.name}',
          onPick: (k) => _kind = k,
        ),
        if (_kind != PlanKind.annual) ...[
          SectionTitle(s.chooseTopic),
          AsyncView<List<CurriculumTopic>>(
            key: ValueKey('${_class.grade} ${_class.subject}'),
            load: () => backend.topics(_class.grade, _class.subject),
            builder: (context, topics) {
              if (topics.isEmpty) return Notice(s.noTopics);
              final chosen = topics.where((t) => t.id == _topicId).firstOrNull;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _choices<CurriculumTopic>(
                    options: topics,
                    selected: chosen,
                    label: s.topicName,
                    id: (t) => 'topic-${t.id}',
                    onPick: (t) {
                      if (t.id != _topicId) _part = 0;
                      _topicId = t.id;
                    },
                  ),
                  if (chosen != null && chosen.parts.length > 1) ...[
                    SectionTitle(s.choosePart),
                    _choices<int>(
                      options: [for (var i = 0; i < chosen.parts.length; i++) i],
                      selected: _part,
                      label: (i) => s.ne ? chosen.parts[i].$1 : chosen.parts[i].$2,
                      id: (i) => 'part-$i',
                      onPick: (i) => _part = i,
                    ),
                  ],
                ],
              );
            },
          ),
          SectionTitle(_kind == PlanKind.weekly ? s.chooseWeek : s.chooseDay),
          _choices<DateTime>(
            options: _days,
            selected: _day,
            label: s.shortDate,
            id: (d) => 'day-${d.month}-${d.day}',
            onPick: (d) => _day = d,
          ),
        ],
        if (_kind == PlanKind.daily || _kind == PlanKind.practical) ...[
          SectionTitle(s.chooseLength),
          _choices<int>(
            options: const [35, 45, 60, 90],
            selected: _minutes,
            label: s.minutes,
            id: (m) => 'minutes-$m',
            onPick: (m) => _minutes = m,
          ),
        ],
        const SizedBox(height: 24),
        if (_error != null) ...[ErrorText(_error!), const SizedBox(height: 12)],
        FilledButton(
          key: const Key('create-draft'),
          onPressed: _busy ? null : () => _create(s),
          child: Text(s.createDraft),
        ),
      ],
    );
  }
}
