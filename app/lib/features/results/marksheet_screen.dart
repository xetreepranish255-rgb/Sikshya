import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/grading.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

/// The marksheet of one student in one exam, which can be saved as a picture.
class MarksheetScreen extends StatefulWidget {
  const MarksheetScreen({super.key, required this.sheet, required this.name, required this.nameNe});

  final Marksheet sheet;
  final String name;
  final String nameNe;

  @override
  State<MarksheetScreen> createState() => _MarksheetScreenState();
}

class _MarksheetScreenState extends State<MarksheetScreen> {
  final _picture = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = S(AppScope.read(context).isNepali).cannotSave;
    final button = context.findRenderObject() as RenderBox?;
    setState(() => _busy = true);
    try {
      final box = _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      const file = 'marksheet.png';
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png', name: file)],
        fileNameOverrides: const [file],
        // Needed on an iPad, where the share window points at something.
        sharePositionOrigin:
            button == null ? null : button.localToGlobal(Offset.zero) & button.size,
      ));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: appBar(s.marksheet),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RepaintBoundary(
                    key: _picture,
                    child: _Sheet(widget.sheet, s.ne ? widget.nameNe : widget.name),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('share-marksheet'),
                    onPressed: _busy ? null : _share,
                    child: Text(s.saveMarksheet),
                  ),
                  const SizedBox(height: 12),
                  Notice(s.saveMarksheetNote),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet(this.sheet, this.name);

  final Marksheet sheet;
  final String name;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final school = app.session?.displaySchool(s.ne) ?? '';
    final first = sheet.results.first;
    final gpa = sheet.gpa;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.green, width: 2),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Image.asset('assets/logo.png', height: 48, excludeFromSemantics: true)),
          _centre(school, 20, FontWeight.w800),
          _centre(s.exam(sheet.exam), 16, FontWeight.w600),
          _centre(s.marksheet, 16, FontWeight.w600),
          if (app.exploring) _centre(s.sampleOnly, 14, FontWeight.w700, AppColors.error),
          const SizedBox(height: 12),
          Text('${s.studentName}: $name', style: const TextStyle(fontSize: 16, height: 1.5)),
          Text(s.className(first.classGrade, first.section),
              style: const TextStyle(fontSize: 16, height: 1.5)),
          const SizedBox(height: 10),
          Table(
            border: TableBorder.all(color: AppColors.line),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(1.4),
              4: FlexColumnWidth(1.4),
            },
            children: [
              TableRow(
                decoration: const BoxDecoration(color: AppColors.tint),
                children: [
                  _cell(s.subjectWord, bold: true, left: true),
                  _cell(s.creditHour, bold: true),
                  _cell(s.marksGot, bold: true),
                  _cell(s.gradeWord, bold: true),
                  _cell(s.gradePoint, bold: true),
                ],
              ),
              for (final r in sheet.results)
                TableRow(
                  children: [
                    _cell(s.ne ? r.subjectNe : r.subject, left: true),
                    _cell(s.n(creditHours(r.classGrade, r.subject))),
                    _cell(r.marks == null ? s.absent : s.marksOf(r.marks!, r.fullMarks)),
                    _cell(r.grade?.letter ?? '-', bold: true),
                    _cell(r.grade?.point == null ? '-' : s.n(r.grade!.point!.toStringAsFixed(1))),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            key: const Key('gpa'),
            color: AppColors.tint,
            padding: const EdgeInsets.all(12),
            child: Text(
              gpa != null
                  ? '${s.gpa}: ${s.n(gpa.toStringAsFixed(2))}'
                  : sheet.missing.isNotEmpty
                      ? s.gpaWaits(sheet.missing.map((m) => s.ne ? m.$1 : m.$2).join(', '))
                      : s.noGpa,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: gpa == null ? 15 : 22, height: 1.4, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          Text(s.gradeKey, style: const TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 40),
          Row(
            children: [
              for (final who in [s.classTeacher, s.principal])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: AppColors.ink))),
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(who,
                          textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(s.notCertificate,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _centre(String text, double size, FontWeight weight, [Color? color]) => Text(text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: size, height: 1.4, fontWeight: weight, color: color));

  Widget _cell(String text, {bool bold = false, bool left = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        child: Text(text,
            textAlign: left ? TextAlign.start : TextAlign.center,
            style: TextStyle(
                fontSize: 14, height: 1.3, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      );
}
