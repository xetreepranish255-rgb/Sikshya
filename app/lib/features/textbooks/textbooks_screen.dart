import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/curriculum.dart';
import '../../data/models.dart';
import '../../data/textbooks.dart';
import '../../shared/widgets.dart';

/// Opens a link outside the app. Tests replace it.
Future<bool> Function(Uri uri) openLink = (uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');

/// Official textbooks by class and subject, for teachers and students.
class TextbooksScreen extends StatefulWidget {
  const TextbooksScreen({super.key});

  @override
  State<TextbooksScreen> createState() => _TextbooksScreenState();
}

class _TextbooksScreenState extends State<TextbooksScreen> {
  int _grade = 9;
  (String, String) _subject = curriculumSubjects.first;

  Future<void> _open(Textbook book) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = S.of(context).cannotOpen;
    var opened = false;
    try {
      opened = await openLink(Uri.parse(book.url));
    } on Exception {
      // Reported below, the same as a link that did not open.
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final title = '${s.ne ? _subject.$1 : _subject.$2}, ${s.className(_grade, '').trim()}';
    return Scaffold(
      appBar: appBar(s.textbooks),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.chooseClass),
              ChoiceWrap<int>(
                options: curriculumGrades,
                selected: _grade,
                label: (g) => s.className(g, '').trim(),
                id: (g) => 'books-$g',
                onPick: (g) => setState(() => _grade = g),
              ),
              SectionTitle(s.chooseSubject),
              ChoiceWrap<(String, String)>(
                options: curriculumSubjects,
                selected: _subject,
                label: (t) => s.ne ? t.$1 : t.$2,
                id: (t) => 'books-${t.$2}',
                onPick: (t) => setState(() => _subject = t),
              ),
              SectionTitle(s.textbooks),
              for (final b in textbooksFor(_grade, _subject.$2))
                Semantics(
                  link: true,
                  child: InfoRow(
                    key: Key(b.inNepali ? 'book-ne' : 'book-en'),
                    title: title,
                    detail: '${s.bookLanguage(b.inNepali)}, ${s.pages(b.pages)}',
                    trailing: const Icon(Icons.open_in_new, color: AppColors.green),
                    onTap: () => _open(b),
                  ),
                ),
              const SizedBox(height: 16),
              Notice(s.textbooksNote),
            ],
          ),
        ),
      ),
    );
  }
}
