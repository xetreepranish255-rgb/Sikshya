import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

/// Published results of one student, newest first.
class ResultsList extends StatelessWidget {
  const ResultsList({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return AsyncView<List<TestResult>>(
      key: ValueKey('$studentId ${app.dataVersion}'),
      load: () => app.backend.results(studentId),
      builder: (context, list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list.isEmpty) Notice(s.noResults),
          for (final (i, r) in list.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SoftCard(child: _ResultCard(key: Key('result-$i'), r)),
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.result, {super.key});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final marks = result.marks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(s.ne ? result.subjectNe : result.subject,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            if (marks == null)
              Tag(s.absent, color: AppColors.marigold)
            else
              Text(s.marksOf(marks, result.fullMarks),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ],
        ),
        Text('${result.title}, ${s.shortDate(result.heldOn)}',
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
        if (marks != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: marks / result.fullMarks,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                  color: AppColors.green,
                  backgroundColor: AppColors.tint,
                ),
              ),
              const SizedBox(width: 12),
              Text(s.percent((marks * 100 / result.fullMarks).round()),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ],
    );
  }
}

/// A student's own results.
class MyResultsScreen extends StatelessWidget {
  const MyResultsScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: appBar(S.of(context).myResults),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: ResultsList(studentId: studentId),
          ),
        ),
      );
}
