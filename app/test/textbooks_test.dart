import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/data/curriculum.dart';
import 'package:shiksha_setu/data/textbooks.dart';

void main() {
  test('every class and subject has an official textbook', () {
    for (final grade in curriculumGrades) {
      for (final (_, subject) in curriculumSubjects) {
        final books = textbooksFor(grade, subject);
        // Science and Mathematics come in both languages.
        final both = subject == 'Science' || subject == 'Mathematics';
        expect(books.length, both ? 2 : 1, reason: '$grade $subject');
        expect(books.map((b) => b.inNepali).toSet().length, books.length);
      }
    }
    expect(textbooks.length, 21);
  });

  test('books open only from the government server, each from its own file', () {
    for (final b in textbooks) {
      final uri = Uri.parse(b.url);
      expect(uri.scheme, 'https');
      expect(uri.host, 'giwmscdnone.gov.np');
      expect(uri.path, endsWith('.pdf'));
    }
    expect(textbooks.map((b) => b.url).toSet().length, textbooks.length);
  });
}
