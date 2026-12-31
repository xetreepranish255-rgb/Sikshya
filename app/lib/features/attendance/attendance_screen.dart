import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// School days that can still be entered or corrected, newest first.
List<DateTime> recentSchoolDays(DateTime now, Set<int> weeklyHolidays) => [
      for (var back = 0; back <= attendanceDays; back++)
        if (dayOf(now).subtract(Duration(days: back)) case final day
            when !weeklyHolidays.contains(day.weekday))
          day,
    ];

/// A teacher takes attendance here, one class and one day at a time.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String? _sectionId;
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final days = recentSchoolDays(app.now, app.session?.weeklyHolidays ?? const {});
    return Scaffold(
      appBar: appBar(s.takeAttendance),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: AsyncView<List<TaughtClass>>(
            load: app.backend.taughtClasses,
            builder: (context, classes) {
              if (classes.isEmpty) return Notice(s.noTaughtClass);
              if (days.isEmpty) return Notice(s.noClasses);
              // A teacher of two subjects in a class takes attendance once.
              final sections = {for (final c in classes) c.sectionId: c}.values.toList();
              final section = sections.firstWhere((c) => c.sectionId == _sectionId,
                  orElse: () => sections.first);
              final day = days.contains(_day) ? _day! : days.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(s.chooseClass),
                  ChoiceWrap<TaughtClass>(
                    options: sections,
                    selected: section,
                    label: (c) => s.className(c.grade, c.section),
                    id: (c) => 'attendance-${c.sectionId}',
                    onPick: (c) => setState(() => _sectionId = c.sectionId),
                  ),
                  SectionTitle(s.whichDay),
                  ChoiceWrap<DateTime>(
                    options: days,
                    selected: day,
                    label: s.shortDate,
                    id: (d) => 'day-${d.month}-${d.day}',
                    onPick: (d) => setState(() => _day = d),
                  ),
                  SectionTitle(s.students),
                  AsyncView<(List<Person>, Map<String, Presence>)>(
                    key: ValueKey('${section.sectionId} $day ${app.dataVersion}'),
                    load: () => (
                      app.backend.studentsIn(section.sectionId),
                      app.backend.attendance(section.sectionId, day),
                    ).wait,
                    builder: (context, data) => _Roster(
                        sectionId: section.sectionId, day: day, students: data.$1, saved: data.$2),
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

class _Roster extends StatefulWidget {
  const _Roster(
      {required this.sectionId, required this.day, required this.students, required this.saved});

  final String sectionId;
  final DateTime day;
  final List<Person> students;
  final Map<String, Presence> saved;

  @override
  State<_Roster> createState() => _RosterState();
}

class _RosterState extends State<_Roster> {
  /// Everyone counts as present until the teacher says otherwise.
  late final Map<String, Presence> _entries = {
    for (final st in widget.students) st.id: widget.saved[st.id] ?? Presence.present,
  };
  bool _busy = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final app = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await app.backend.saveAttendance(widget.sectionId, widget.day, _entries);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(S(app.isNepali).attendanceSaved)));
      app.dataChanged();
    } on BackendException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final taken = widget.saved.isNotEmpty;
    final present = _entries.values.where((p) => p == Presence.present).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(taken ? s.attendanceTaken : s.attendanceNotTaken,
            color: taken ? AppColors.tint : AppColors.pale),
        const SizedBox(height: 12),
        for (final st in widget.students)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.ne ? st.nameNe : st.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ChoiceWrap<Presence>(
                    options: Presence.values,
                    selected: _entries[st.id],
                    label: s.presence,
                    id: (p) => '${p.name}-${st.id}',
                    onPick: (p) => setState(() => _entries[st.id] = p),
                  ),
                ],
              ),
            ),
          ),
        Text(s.presentOf(present, widget.students.length),
            key: const Key('present-count'),
            style: const TextStyle(fontSize: 17, height: 1.8, fontWeight: FontWeight.w700)),
        if (_failed) ...[ErrorText(s.noConnection), const SizedBox(height: 12)],
        FilledButton(
          key: const Key('save-attendance'),
          onPressed: _busy ? null : _save,
          child: Text(s.saveAttendance),
        ),
        const SizedBox(height: 12),
        Notice(s.attendanceNote),
      ],
    );
  }
}
