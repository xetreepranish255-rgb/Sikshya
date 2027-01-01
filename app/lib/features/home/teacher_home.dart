import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import '../attendance/attendance_screen.dart';
import '../exams/exam_screen.dart';
import '../fun/fun_rows.dart';
import '../homework/teacher_homework_tab.dart';
import '../lesson_plans/new_plan_screen.dart';
import '../lesson_plans/plans_tab.dart';
import '../notes/notes_screen.dart';
import '../notices/notices_screen.dart';
import '../textbooks/textbooks_screen.dart';
import 'home_header.dart';

enum TeacherTab { home, classes, messages, calendar, reports }

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key, required this.session, required this.openTab});

  final Session session;
  final void Function(TeacherTab tab) openTab;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    void plans() => open(const PlansTab());
    void homework() => open(const TeacherHomeworkTab());
    void tab(TeacherTab t) => openTab(t);
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        HomeHeader(session: session),
        const SizedBox(height: 14),
        _Banner(onTap: plans),
        const SizedBox(height: 14),
        _TileGrid([
          _Tile('lesson-plan', Icons.edit_calendar_outlined, 'Lesson Plan', 'पाठ योजना',
              const Color(0xFFA36BDD), const Color(0xFF6C44BA), plans),
          _Tile('class-routine', Icons.calendar_month_outlined, 'Class Routine',
              'कक्षा तालिका', const Color(0xFF2B86D8), const Color(0xFF0363B5),
              () => tab(TeacherTab.classes)),
          _Tile('homework', Icons.assignment_turned_in_outlined, 'Homework', 'गृहकार्य',
              const Color(0xFFE98A0B), const Color(0xFFB9500D), homework),
          _Tile('notes', Icons.library_books_outlined, 'Teaching Notes',
              'शैक्षिक नोटहरू', const Color(0xFF078A47), const Color(0xFF045F3C),
              () => open(const NotesScreen())),
          _Tile('questions', Icons.question_answer_outlined, 'Q&A', 'विद्यार्थी प्रश्न-उत्तर',
              const Color(0xFFEA5686), const Color(0xFFC0245F),
              () => tab(TeacherTab.messages)),
          _Tile('practical', Icons.science_outlined, 'Practical Plan', 'प्रायोगिक योजना',
              const Color(0xFF1B92BD), const Color(0xFF026A97),
              () => open(const NewPlanScreen(kind: PlanKind.practical))),
          const _Tile('video', Icons.smart_display_outlined, 'Video Lessons',
              'शैक्षिक भिडियो', Color(0xFF7348D4), Color(0xFF372F99), null),
          _Tile('exam', Icons.quiz_outlined, 'Exam & Quiz', 'परीक्षा / क्विज',
              const Color(0xFF8D70E8), const Color(0xFF5647CF),
              () => open(const ExamScreen())),
          _Tile('progress', Icons.bar_chart, 'Student Progress', 'विद्यार्थी प्रगति',
              const Color(0xFF4F9A1C), const Color(0xFF237D32),
              () => tab(TeacherTab.reports)),
          _Tile('calendar', Icons.event_note_outlined, 'Academic Calendar', 'शैक्षिक पात्रो',
              const Color(0xFF1D86C0), const Color(0xFF02629A),
              () => tab(TeacherTab.calendar)),
          _Tile('notices', Icons.campaign_outlined, 'Notices & Updates',
              'सूचना / अपडेट', const Color(0xFFD25A20), const Color(0xFF96381F),
              () => open(const NoticesScreen())),
          _Tile('library', Icons.folder_outlined, 'Resource Library', 'स्रोत सामग्री',
              const Color(0xFF1A89C4), const Color(0xFF01609F),
              () => open(const TextbooksScreen())),
        ]),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(s.todaysTasks,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  TextButton(
                    key: const Key('view-all'),
                    onPressed: () => tab(TeacherTab.classes),
                    child: Text(s.viewAll,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              AsyncView<TeacherDashboard>(
                key: ValueKey(app.dataVersion),
                load: app.backend.teacherDashboard,
                builder: (context, data) {
                  final holiday = session.weeklyHolidays.contains(app.now.weekday);
                  final missing = data.periods.where((p) => !p.hasPlan).toList();
                  return Column(
                    children: [
                      if (holiday)
                        _Task(text: s.noClasses, done: true)
                      else if (missing.isEmpty)
                        _Task(text: s.plansReady, done: true, onTap: plans),
                      if (!holiday)
                        _Task(
                          key: const Key('open-attendance'),
                          text: s.attendanceTask(data.attendanceLeft),
                          done: data.attendanceLeft == 0,
                          onTap: () => open(const AttendanceScreen()),
                        ),
                      if (!holiday)
                        for (final p in missing)
                          _Task(
                            key: Key('task-plan-${p.sectionId}'),
                            text: s.makePlanFor(
                                '${s.className(p.grade, p.section)}, ${s.ne ? p.subjectNe : p.subject}'),
                            onTap: () => open(NewPlanScreen(sectionId: p.sectionId)),
                          ),
                      _Task(
                        key: const Key('open-homework'),
                        text: s.checkHomework(data.toReview),
                        done: data.toReview == 0,
                        onTap: homework,
                      ),
                      _Task(
                        key: const Key('open-questions'),
                        text: s.answerQuestions(data.openQuestions),
                        done: data.openQuestions == 0,
                        onTap: () => tab(TeacherTab.messages),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const FunRows(),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Material(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('banner'),
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Image.asset('assets/checklist.png',
                    height: double.infinity, fit: BoxFit.fitHeight, excludeFromSemantics: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 150, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.prepareTitle,
                      style: const TextStyle(
                          fontSize: 19,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(s.prepareBody,
                      style: const TextStyle(fontSize: 14, height: 1.45, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile {
  const _Tile(this.id, this.icon, this.en, this.ne, this.top, this.bottom, this.onTap);

  final String id;
  final IconData icon;
  final String en;
  final String ne;
  final Color top;
  final Color bottom;

  /// Null for a part of the app that is not built yet.
  final VoidCallback? onTap;
}

class _TileGrid extends StatelessWidget {
  const _TileGrid(this.tiles);

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // Four in a row as designed, fewer when the text is set very large.
          final big = MediaQuery.textScalerOf(context).scale(10) > 13;
          final columns = big ? 3 : 4;
          final width = (box.maxWidth - 8 * (columns - 1)) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in tiles) SizedBox(width: width, height: 98, child: _tile(context, t)),
            ],
          );
        },
      );

  Widget _tile(BuildContext context, _Tile t) {
    final s = S.of(context);
    final (first, second) = s.ne ? (t.ne, t.en) : (t.en, t.ne);
    Widget line(String text, double size, FontWeight weight) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text,
              style: TextStyle(
                  fontSize: size, height: 1.3, fontWeight: weight, color: Colors.white)),
        );
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [t.top, t.bottom],
            ),
          ),
          child: InkWell(
            key: Key('tile-${t.id}'),
            borderRadius: BorderRadius.circular(14),
            onTap: t.onTap ?? () => showSoon(context, first),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(t.icon, size: 34, color: Colors.white),
                            const SizedBox(height: 4),
                            line(first, 14, FontWeight.w700),
                            line(second, 12, FontWeight.w500),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (t.onTap == null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(6)),
                      child: Text(s.soon,
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w700, color: t.bottom)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line that ticks itself once the work is done. Tapping opens the work.
class _Task extends StatelessWidget {
  const _Task({super.key, required this.text, this.done = false, this.onTap});

  final String text;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              Icon(done ? Icons.check_box : Icons.check_box_outline_blank,
                  color: done ? AppColors.green : AppColors.outline),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 16, height: 1.35))),
              if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      );
}
