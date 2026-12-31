import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/grading.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import '../attendance/attendance_card.dart';
import 'marksheet_screen.dart';

/// Published results of one student: marksheets first, then every test.
class ResultsList extends StatelessWidget {
  const ResultsList(
      {super.key, required this.studentId, required this.name, required this.nameNe});

  final String studentId;
  final String name;
  final String nameNe;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return AsyncView<(List<TestResult>, List<SchoolSubject>)>(
      key: ValueKey('$studentId ${app.dataVersion}'),
      load: () async {
        final results = await app.backend.results(studentId);
        return (
          results,
          [
            for (final grade in {for (final r in results) r.classGrade})
              ...await app.backend.subjects(grade),
          ],
        );
      },
      builder: (context, data) => _list(context, s, data.$1, data.$2),
    );
  }

  Widget _list(
          BuildContext context, S s, List<TestResult> list, List<SchoolSubject> subjects) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list.isEmpty) Notice(s.noResults),
          for (final sheet in Marksheet.from(list, subjects))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton(
                key: Key('marksheet-${sheet.exam.name}'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => MarksheetScreen(sheet: sheet, name: name, nameNe: nameNe))),
                child: Text(s.openMarksheet(s.exam(sheet.exam)), textAlign: TextAlign.center),
              ),
            ),
          for (final (i, r) in list.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SoftCard(child: _ResultCard(key: Key('result-$i'), r)),
            ),
          if (list.any((r) => r.grade == Grade.notGraded)) Notice(s.notGradedMeans),
        ],
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.result, {super.key});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final marks = result.marks;
    final grade = result.grade;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.ne ? result.subjectNe : result.subject,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text('${s.testName(result.exam, result.title)}, ${s.shortDate(result.heldOn)}',
                  style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
              if (marks != null)
                Text(
                    '${s.marksOf(marks, result.fullMarks)}, '
                    '${s.percent(percentOf(marks, result.fullMarks))}',
                    style: const TextStyle(fontSize: 15, height: 1.5)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (grade == null)
          Tag(s.absent, color: AppColors.marigold)
        else
          Column(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 58),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: grade == Grade.notGraded ? AppColors.marigold : AppColors.tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(grade.letter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              ),
              if (grade.point != null)
                Text(s.points(grade.point!),
                    style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.muted)),
            ],
          ),
      ],
    );
  }
}

/// The attendance and results of one student on a page of their own.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen(
      {super.key,
      required this.title,
      required this.studentId,
      required this.name,
      required this.nameNe});

  final String title;
  final String studentId;
  final String name;
  final String nameNe;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: appBar(title),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(S.of(context).attendance),
                AttendanceCard(studentId: studentId),
                SectionTitle(S.of(context).results),
                ResultsList(studentId: studentId, name: name, nameNe: nameNe),
              ],
            ),
          ),
        ),
      );
}
