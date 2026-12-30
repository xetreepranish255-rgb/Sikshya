import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import 'plan_screen.dart';

class NewPlanScreen extends StatelessWidget {
  const NewPlanScreen({super.key, this.sectionId});

  /// Chosen in advance when the teacher taps a class on the home screen.
  final String? sectionId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.sky,
        surfaceTintColor: Colors.transparent,
        title: Text(s.newPlan,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: AsyncView<List<TaughtClass>>(
            load: AppScope.read(context).backend.taughtClasses,
            builder: (context, classes) =>
                _PlanForm(classes: classes, sectionId: sectionId),
          ),
        ),
      ),
    );
  }
}

class _PlanForm extends StatefulWidget {
  const _PlanForm({required this.classes, this.sectionId});

  final List<TaughtClass> classes;
  final String? sectionId;

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  late TaughtClass _class = widget.classes.firstWhere(
    (c) => c.sectionId == widget.sectionId,
    orElse: () => widget.classes.first,
  );
  late final List<DateTime> _days;
  late DateTime _day;
  PlanKind _kind = PlanKind.daily;
  String? _topicId;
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
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              key: Key(id(option)),
              label: Text(label(option)),
              selected: option == selected,
              selectedColor: AppColors.sky,
              backgroundColor: Colors.white,
              onSelected: (_) => setState(() {
                _error = null;
                onPick(option);
              }),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backend = AppScope.of(context).backend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(s.sampleTopics),
        SectionTitle(s.chooseClass),
        _choices<TaughtClass>(
          options: widget.classes,
          selected: _class,
          label: (c) =>
              '${s.className(c.grade, c.section)}, ${s.ne ? c.subjectNe : c.subject}',
          id: (c) => 'class-${c.sectionId}',
          onPick: (c) {
            if (c.grade != _class.grade) _topicId = null;
            _class = c;
          },
        ),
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
            key: ValueKey(_class.grade),
            load: () => backend.topics(_class),
            builder: (context, topics) => topics.isEmpty
                ? Notice(s.noTopics)
                : _choices<String>(
                    options: [for (final t in topics) t.id],
                    selected: _topicId,
                    label: (id) {
                      final t = topics.firstWhere((t) => t.id == id);
                      return s.ne ? t.titleNe : t.title;
                    },
                    id: (id) => 'topic-$id',
                    onPick: (id) => _topicId = id,
                  ),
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
