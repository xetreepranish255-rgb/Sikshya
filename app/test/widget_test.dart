import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/app.dart';
import 'package:shiksha_setu/core/app_state.dart';
import 'package:shiksha_setu/data/gk_bank.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/traditional_riddles.dart';
import 'package:shiksha_setu/features/fun/riddles_screen.dart';
import 'package:shiksha_setu/features/textbooks/textbooks_screen.dart';

void main() {
  // 11:15 on Wednesday 30 December 2026 in Nepal.
  final classTime = DateTime.utc(2026, 12, 30, 5, 30);

  Future<void> open(WidgetTester tester, {DateTime? at}) async {
    // Tall enough that nothing needs scrolling.
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ShikshaSetuApp(
      state: AppState(
        MockBackend(latency: Duration.zero, clock: () => at ?? classTime),
        clock: () => at ?? classTime,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    // Let the field finish scrolling itself into view.
    await tester.pumpAndSettle();
  }

  Future<void> demo(WidgetTester tester, String account) async {
    await tap(tester, 'guest');
    await tap(tester, account);
  }

  testWidgets('teacher sees today and the current class', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    expect(find.text('नमस्ते, सरिता अधिकारी'), findsOneWidget);
    expect(find.text('बुधबार, १५ पुस २०८३'), findsOneWidget);
    await tap(tester, 'nav-classes');
    expect(find.text('अहिले'), findsOneWidget);
  });

  testWidgets('student sees homework in English after switching', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('language-English')));
    await tester.pumpAndSettle();
    await demo(tester, 'demo-student');
    expect(find.textContaining('Due tomorrow'), findsOneWidget);
    expect(find.text('Wednesday, 15 Poush 2083'), findsOneWidget);
  });

  testWidgets('no classes are shown on the weekly holiday', (tester) async {
    await open(tester, at: DateTime.utc(2027, 1, 2, 5, 30)); // Saturday
    await demo(tester, 'demo-teacher');
    await tap(tester, 'nav-classes');
    expect(find.text('आज कक्षा छैन। साप्ताहिक बिदा।'), findsOneWidget);
    expect(find.text('अहिले'), findsNothing);
  });

  testWidgets('empty and wrong sign-in details are explained', (tester) async {
    await open(tester);
    await tap(tester, 'login');
    await tap(tester, 'sign-in');
    expect(find.text('यो विवरण चाहिन्छ'), findsNWidgets(3));
    await type(tester, 'school-code', 'NAMUNA01');
    await type(tester, 'login-id', 'T-014');
    await type(tester, 'password', 'wrong');
    await tap(tester, 'sign-in');
    expect(find.textContaining('विवरण मिलेन'), findsOneWidget);
    await type(tester, 'password', 'demo1234');
    await tap(tester, 'sign-in');
    expect(find.text('नमस्ते, सरिता अधिकारी'), findsOneWidget);
    // A real sign-in never offers to change role.
    expect(find.byKey(const Key('role-student')), findsNothing);
  });

  testWidgets('a school registers in Nepali digits and is approved', (tester) async {
    await open(tester);
    await tap(tester, 'register');
    await type(tester, 'name-ne', 'परीक्षण विद्यालय');
    await type(tester, 'name-en', 'Test School');
    await type(tester, 'iemis', '३००००००३');
    await type(tester, 'province', 'Koshi');
    await type(tester, 'district', 'Jhapa');
    await type(tester, 'municipality', 'Shivasatakshi');
    await type(tester, 'ward', '५');
    await tap(tester, 'next');
    await type(tester, 'head-name', 'Test Head');
    await type(tester, 'phone', '९८००००००३');
    await type(tester, 'new-password', 'long-enough');
    await tap(tester, 'submit-registration');
    expect(find.text('दर्ता पठाइयो'), findsOneWidget);
    await tap(tester, 'done');

    await demo(tester, 'demo-superAdmin');
    expect(find.text('परीक्षण विद्यालय'), findsOneWidget);
    await tap(tester, 'approve-30000003');
    expect(find.text('विद्यालय स्वीकृत भयो'), findsOneWidget);
    await tap(tester, 'close-approved');
    expect(find.text('परीक्षण विद्यालय'), findsNothing);
  });

  testWidgets('signing out returns to the sign-in screen', (tester) async {
    await open(tester);
    await demo(tester, 'demo-schoolAdmin');
    await tap(tester, 'menu');
    await tap(tester, 'sign-out');
    expect(find.byKey(const Key('login')), findsOneWidget);
  });

  testWidgets('teacher drafts, edits and approves a plan for the class without one',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    expect(find.byKey(const Key('task-plan-s-9b')), findsOneWidget);
    await tap(tester, 'nav-classes');
    expect(find.text('पाठ योजना तयार छैन'), findsOneWidget);

    await tap(tester, 'period-765'); // 9 B has no plan
    await tap(tester, 'create-draft');
    expect(find.text('पहिले एकाइ छान्नुहोस्।'), findsOneWidget);
    await tap(tester, 'topic-g9-science-5');
    await tap(tester, 'part-2');
    await tap(tester, 'create-draft');
    expect(find.textContaining('यो मस्यौदा हो'), findsOneWidget);

    await tap(tester, 'edit-plan');
    await type(tester, 'plan-title', 'मेरो आफ्नै शीर्षक');
    await tap(tester, 'save-plan');
    expect(find.text('मेरो आफ्नै शीर्षक'), findsOneWidget);

    await tap(tester, 'approve-plan');
    expect(find.textContaining('यो योजना स्वीकृत छ'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('पाठ योजना तयार छैन'), findsNothing);
  });

  testWidgets('a teacher plans a lesson for any class and subject', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(320, 2400);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-lesson-plan');
    await tap(tester, 'new-plan');
    await tap(tester, 'class-other');
    await tap(tester, 'plan-grade-6');
    await tap(tester, 'plan-Health and Creative Arts');
    expect(find.textContaining('२०७७'), findsOneWidget);
    await tap(tester, 'topic-g6-health-3');
    await tap(tester, 'create-draft');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('कक्षा ६'), findsOneWidget);
    expect(find.textContaining('भात, दाल र तरकारी'), findsOneWidget);
  });

  testWidgets('Social Studies says when its new curriculum starts', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-lesson-plan');
    await tap(tester, 'new-plan');
    await tap(tester, 'class-other');
    await tap(tester, 'plan-Social Studies');
    expect(find.textContaining('२०८४'), findsOneWidget);
  });

  testWidgets('leaving the editor with changes asks first', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'nav-classes');
    await tap(tester, 'period-615');
    await tap(tester, 'edit-plan');
    await type(tester, 'plan-title', 'x');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('सुरक्षित नगरी बाहिर जाने?'), findsOneWidget);
    await tap(tester, 'dialog-no');
    expect(find.byKey(const Key('save-plan')), findsOneWidget);
  });

  testWidgets('a plan can be deleted from the plans list', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-lesson-plan');
    final plan = find.textContaining('ध्वनि');
    expect(plan, findsOneWidget);
    await tester.tap(plan);
    await tester.pumpAndSettle();
    await tap(tester, 'delete-plan');
    await tap(tester, 'dialog-yes');
    expect(find.textContaining('ध्वनि'), findsNothing);
  });

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> switchTo(WidgetTester tester, String account) async {
    await tap(tester, 'menu');
    await tap(tester, 'sign-out');
    await demo(tester, account);
  }

  testWidgets('homework goes from student to teacher and back', (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    await tap(tester, 'homework-inertia');
    await tap(tester, 'hand-in');
    expect(find.text('बुझाउनुअघि उत्तर लेख्नुहोस्।'), findsOneWidget);
    await type(tester, 'answer', 'मेरो उत्तर');
    await tap(tester, 'hand-in');
    expect(find.byKey(const Key('homework-inertia')), findsNothing);

    await switchTo(tester, 'demo-teacher');
    await tap(tester, 'open-homework');
    await tap(tester, 'homework-inertia');
    await tester.tap(find.text('आरव राई'));
    await tester.pumpAndSettle();
    expect(find.text('मेरो उत्तर'), findsOneWidget);
    await tap(tester, 'result-redo');
    await tap(tester, 'send-feedback');
    expect(find.text('के सुधार्ने भनेर लेख्नुहोस्।'), findsOneWidget);
    await type(tester, 'feedback', 'दुई उदाहरण थप्नुहोस्');
    await tap(tester, 'send-feedback');
    await back(tester);
    await back(tester);

    await switchTo(tester, 'demo-student');
    await tap(tester, 'homework-inertia');
    expect(find.text('दुई उदाहरण थप्नुहोस्'), findsOneWidget);
    expect(find.text('मेरो उत्तर'), findsOneWidget);
  });

  testWidgets('teacher sets homework for a class', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'open-homework');
    await tap(tester, 'new-homework');
    await tap(tester, 'give-homework');
    expect(find.text('अलि प्रस्ट लेख्नुहोस्'), findsNWidgets(2));
    await type(tester, 'homework-title', 'नयाँ अभ्यास');
    await type(tester, 'homework-instructions', 'पाँच प्रश्न हल गर्नुहोस्');
    await tap(tester, 'give-homework');
    expect(find.text('नयाँ अभ्यास'), findsOneWidget);
  });

  testWidgets('a question goes to the teacher, is answered and can be reported',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    await tap(tester, 'nav-messages');
    await tap(tester, 'ask');
    await type(tester, 'question-text', 'मलाई ९८१२३४५६७८ मा फोन गर्नुहोस्');
    await tap(tester, 'send-question');
    expect(find.text('सुरक्षाका लागि फोन नम्बर पठाउन मिल्दैन।'), findsOneWidget);
    await type(tester, 'question-text', 'आकाश किन नीलो देखिन्छ?');
    await tap(tester, 'send-question');
    expect(find.text('आकाश किन नीलो देखिन्छ?'), findsOneWidget);

    await switchTo(tester, 'demo-teacher');
    await tap(tester, 'open-questions');
    await tester.tap(find.text('आकाश किन नीलो देखिन्छ?'));
    await tester.pumpAndSettle();
    await type(tester, 'reply-text', 'हावाले नीलो प्रकाश बढी छर्छ।');
    await tap(tester, 'send-reply');
    expect(find.text('हावाले नीलो प्रकाश बढी छर्छ।'), findsOneWidget);
    await tap(tester, 'report');
    await type(tester, 'reason', 'जाँच्नका लागि');
    await tap(tester, 'dialog-yes');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await switchTo(tester, 'demo-schoolAdmin');
    await tap(tester, 'open-reports');
    await tester.tap(find.text('आकाश किन नीलो देखिन्छ?').first);
    await tester.pumpAndSettle();
    expect(find.text('जाँच्नका लागि'), findsOneWidget);
    expect(find.byKey(const Key('reply-text')), findsNothing);
    await tap(tester, 'close-report');
    expect(find.text('जाँच्नका लागि'), findsNothing);
  });

  testWidgets('a guest changes role from the home screen', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'role-student');
    expect(find.byKey(const Key('homework-inertia')), findsOneWidget);
    await tap(tester, 'role-parent');
    expect(find.text('मेरा बालबालिका'), findsOneWidget);
    await tap(tester, 'role-schoolAdmin');
    expect(find.text('४१२'), findsOneWidget);
  });

  testWidgets('home buttons open their part or say it comes later', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-video');
    expect(find.textContaining('पछि थपिनेछ'), findsOneWidget);
    await tap(tester, 'tile-practical');
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('kind-practical'))).selected, isTrue);
    await back(tester);
    await tap(tester, 'tile-progress');
    expect(find.byType(LinearProgressIndicator), findsWidgets);
  });

  testWidgets('teacher reads notes, opens an answer and adds a question',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notes');
    await tap(tester, 'unit-g9-science-7');
    expect(find.textContaining('3000 N'), findsNothing);
    await tap(tester, 'question-1');
    expect(find.textContaining('3000 N'), findsOneWidget);

    await tap(tester, 'add-question');
    await tap(tester, 'save-note');
    expect(find.text('यो विवरण चाहिन्छ'), findsNWidgets(2));
    await type(tester, 'note-question', 'मेरो प्रश्न');
    await type(tester, 'note-text', 'मेरो उत्तर');
    await tap(tester, 'save-note');
    expect(find.text('मेरो प्रश्न'), findsOneWidget);
    expect(find.text('मेरो उत्तर'), findsOneWidget);
  });

  testWidgets('teacher picks another class and subject in the notes', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notes');
    await tap(tester, 'notes-8');
    await tap(tester, 'notes-Mathematics');
    await tap(tester, 'unit-g8-mathematics-8');
    await tap(tester, 'question-0');
    expect(find.textContaining('154 cm²'), findsOneWidget);
  });

  testWidgets('teacher opens an exam question and sees where the topic came', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notes');
    await tap(tester, 'notes-10');
    await tap(tester, 'unit-g10-science-8');
    expect(find.textContaining('यो विषय आएको: SEE 2081'), findsWidgets);
    expect(find.textContaining('2500 N'), findsNothing);
    await tap(tester, 'exam-0');
    expect(find.textContaining('2500 N'), findsOneWidget);
  });

  testWidgets('teacher and student open an official textbook', (tester) async {
    final opened = <Uri>[];
    var works = true;
    final original = openLink;
    addTearDown(() => openLink = original);
    openLink = (uri) async {
      opened.add(uri);
      return works;
    };

    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-library');
    await tap(tester, 'books-10');
    await tap(tester, 'books-Mathematics');
    expect(find.text('गणित, कक्षा १०'), findsNWidgets(2));
    await tap(tester, 'book-en');
    expect(opened.single.host, 'giwmscdnone.gov.np');
    expect(opened.single.path, endsWith('_ehg7se9.pdf'));
    expect(find.textContaining('किताब खुलेन'), findsNothing);

    works = false;
    await tap(tester, 'book-ne');
    expect(find.textContaining('किताब खुलेन'), findsOneWidget);
  });

  testWidgets('students reach the textbooks too', (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    await tap(tester, 'textbooks');
    await tap(tester, 'books-Nepali');
    expect(find.byKey(const Key('book-ne')), findsOneWidget);
    expect(find.byKey(const Key('book-en')), findsNothing);
  });

  testWidgets('the school posts a notice, a student reads it, the school deletes it',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-schoolAdmin');
    await tap(tester, 'home-write-notice');
    await tap(tester, 'post-notice');
    expect(find.text('यो विवरण चाहिन्छ'), findsNWidgets(2));
    await type(tester, 'notice-title', 'भोलि खेलकुद');
    await type(tester, 'notice-text', 'जुत्ता ल्याउनुहोस्।');
    await tap(tester, 'post-notice');
    expect(find.text('भोलि खेलकुद'), findsOneWidget);

    await tap(tester, 'role-student');
    expect(find.text('भोलि खेलकुद'), findsOneWidget);
    await tap(tester, 'open-notices');
    expect(find.text('जुत्ता ल्याउनुहोस्।'), findsOneWidget);
    expect(find.text('शिक्षक बैठक'), findsNothing);
    expect(find.byKey(const Key('write-notice')), findsNothing);
    expect(find.text('हटाउनुहोस्'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tap(tester, 'role-schoolAdmin');
    await tap(tester, 'open-notices');
    await tester.tap(find.text('हटाउनुहोस्').first);
    await tester.pumpAndSettle();
    await tap(tester, 'dialog-yes');
    expect(find.text('भोलि खेलकुद'), findsNothing);
    expect(find.text('शिक्षक बैठक'), findsOneWidget);
  });

  testWidgets('teacher opens notices', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notices');
    expect(find.text('शिक्षक बैठक'), findsOneWidget);
    expect(find.byKey(const Key('write-notice')), findsNothing);
  });

  testWidgets('a parent sees the results of each child', (tester) async {
    await open(tester);
    await demo(tester, 'demo-parent');
    expect(find.text('३८ / ५०, ७६%'), findsOneWidget);
    expect(find.text('B+'), findsWidgets);
    expect(find.textContaining('Unit 7 test'), findsNothing);
    await tap(tester, 'child-student-0815');
    expect(find.textContaining('१८.५ / २०'), findsOneWidget);
    expect(find.textContaining('३८ / ५०'), findsNothing);
  });

  testWidgets('a parent opens the marksheet of a child', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(320, 2400);
    await demo(tester, 'demo-parent');
    await tap(tester, 'marksheet-firstTerminal');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('आरव राई'), findsOneWidget);
    expect(find.text('३८ / ५०'), findsOneWidget);
    // B+ 5, B 5, B+ 4, A 5, A 5 credit hours: 78.8 / 24.
    expect(find.text('GPA: ३.२८'), findsOneWidget);
    expect(find.text('नमुना मात्र'), findsOneWidget);
  });

  testWidgets('the school opens a marksheet with NG, which has no GPA', (tester) async {
    await open(tester);
    await demo(tester, 'demo-schoolAdmin');
    await tap(tester, 'open-marksheets');
    await tap(tester, 'open-student-0809');
    expect(find.textContaining('अवर्गीकृत'), findsOneWidget);
    await tap(tester, 'marksheet-firstTerminal');
    expect(find.text('NG'), findsOneWidget);
    expect(find.textContaining('GPA छैन'), findsOneWidget);
  });

  testWidgets('teacher finishes a draft and the family sees it', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-progress');
    await tap(tester, 'open-test-7');
    await tap(tester, 'publish-marks');
    // Three students have no mark yet.
    expect(find.text('यो विवरण चाहिन्छ'), findsNWidgets(3));
    await type(tester, 'mark-student-0912', '२५');
    await type(tester, 'mark-student-0915', '१४.५');
    await tap(tester, 'absent-student-0921');
    await tap(tester, 'publish-marks');
    expect(find.textContaining('सम्मको अङ्क'), findsOneWidget);
    await type(tester, 'mark-student-0912', '१२');
    await tap(tester, 'publish-marks');
    await tap(tester, 'dialog-yes');
    expect(find.text('मस्यौदा'), findsNothing);

    await tap(tester, 'nav-home');
    await tap(tester, 'role-parent');
    expect(find.textContaining('१६ / २०'), findsOneWidget);
    await tap(tester, 'role-student');
    await tap(tester, 'my-results');
    expect(find.textContaining('१६ / २०'), findsOneWidget);
  });

  testWidgets('teacher enters marks for a new test', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-progress');
    await tap(tester, 'enter-marks');
    await type(tester, 'mark-student-0904', '30');
    await tap(tester, 'save-marks');
    expect(find.textContaining('पहिले नै छ'), findsOneWidget);
    await tap(tester, 'marks-class-s-10b-Science');
    await tap(tester, 'exam-classTest');
    await type(tester, 'test-title', 'कक्षा परीक्षा');
    await type(tester, 'mark-student-1003', '30');
    await tap(tester, 'save-marks');
    expect(find.text('कक्षा परीक्षा'), findsOneWidget);
    expect(find.text('मस्यौदा'), findsNWidgets(2));
  });

  testWidgets('teacher takes attendance and the school sees it', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    expect(find.text('४ कक्षाको हाजिरी लिनुहोस्'), findsOneWidget);
    await tap(tester, 'open-attendance');
    expect(find.text('५ मध्ये ५ उपस्थित'), findsOneWidget);
    await tap(tester, 'absent-student-0904');
    expect(find.text('५ मध्ये ४ उपस्थित'), findsOneWidget);
    await tap(tester, 'save-attendance');
    expect(find.textContaining('लिइसकियो'), findsOneWidget);
    expect(find.text('५ मध्ये ४ उपस्थित'), findsOneWidget);
    await back(tester);
    expect(find.text('३ कक्षाको हाजिरी लिनुहोस्'), findsOneWidget);

    await tap(tester, 'role-schoolAdmin');
    await tap(tester, 'open-attendance');
    expect(find.text('५ मध्ये ४ उपस्थित'), findsOneWidget);
    expect(find.text('लिइएको छैन'), findsNWidgets(3));
    await back(tester);
    await tap(tester, 'role-parent');
    expect(find.text('बुधबार, १५ पुस: अनुपस्थित'), findsOneWidget);
  });

  testWidgets('the school adds a subject, its teacher enters marks, it is on the marksheet',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-schoolAdmin');
    await tap(tester, 'open-subjects');
    await tap(tester, 'subjects-9');
    await tap(tester, 'remove-core-9-Science');
    await tap(tester, 'dialog-yes');
    expect(find.textContaining('अङ्क छन्'), findsOneWidget);
    await tap(tester, 'add-subject');
    await type(tester, 'subject-ne', 'कम्प्युटर');
    await type(tester, 'subject-en', 'Computer');
    await tap(tester, 'teaches-teacher-14');
    await tap(tester, 'save-subject');
    expect(find.text('कम्प्युटर'), findsOneWidget);
    await back(tester);

    await tap(tester, 'role-teacher');
    await tap(tester, 'tile-lesson-plan');
    await back(tester);
    await tap(tester, 'tile-progress');
    await tap(tester, 'enter-marks');
    await tap(tester, 'marks-class-s-9a-Computer');
    for (final id in ['0904', '0901', '0912', '0915', '0921']) {
      await type(tester, 'mark-student-$id', '45');
    }
    await tap(tester, 'publish-marks');
    await tap(tester, 'dialog-yes');
    await tap(tester, 'nav-home');
    await tap(tester, 'role-parent');
    await tap(tester, 'marksheet-firstTerminal');
    expect(find.text('कम्प्युटर'), findsOneWidget);
    expect(find.text('४५ / ५०'), findsOneWidget);
    // 78.8 before, and 4.0 for 4 more credit hours: 94.8 / 28.
    expect(find.text('GPA: ३.३९'), findsOneWidget);
  });

  testWidgets('a student plays the riddles', (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    await tap(tester, 'open-riddles');
    expect(find.text('१६ मध्ये १'), findsOneWidget);
    final shown = tester.widget<Text>(find.byKey(const Key('riddle'))).data;
    final old = traditionalRiddles.firstWhere((r) => r.$1.$1 == shown);
    await tap(tester, 'show-answer');
    expect(find.text(old.$3.$1), findsOneWidget);
    await tap(tester, 'new-riddles');
    expect(find.byKey(const Key('riddle-answer')), findsNothing);
    await tap(tester, 'show-answer');
    expect(find.byKey(const Key('riddle-answer')), findsOneWidget);
    await tap(tester, 'solved');
    await tap(tester, 'show-answer');
    await tap(tester, 'give-village');
    expect(find.text('मिलेको: १   गाउँ दिएको: १'), findsOneWidget);
    for (var i = 2; i < riddleRound; i++) {
      await tap(tester, 'show-answer');
      await tap(tester, 'solved');
    }
    expect(find.textContaining('यो पटकका गाउँखाने कथा सकिए'), findsOneWidget);
    await tap(tester, 'again');
    expect(find.text('मिलेको: ०   गाउँ दिएको: ०'), findsOneWidget);
  });

  testWidgets('a student plays a general knowledge quiz', (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    await tap(tester, 'open-gk');
    await tap(tester, 'gk-2');
    expect(find.text('सगरमाथा'), findsOneWidget);
    await tap(tester, 'gk-4');
    await tap(tester, 'start-quiz');
    final questions = {for (final q in gkBank[4].$2) q.question.$1: q};
    for (var i = 0; i < 10; i++) {
      final shown = tester.widget<Text>(find.byKey(const Key('quiz-question'))).data!;
      final q = questions[shown]!;
      // One wrong answer, then only right ones.
      await tester.tap(find.text(i == 0 ? q.answers[1].$1 : q.right.$1));
      await tester.pumpAndSettle();
      expect(find.textContaining(i == 0 ? 'मिलेन।' : 'ठिक!'), findsOneWidget);
      // A second tap changes nothing.
      await tester.tap(find.byKey(const Key('answer-0')));
      await tester.pumpAndSettle();
      await tap(tester, 'next');
    }
    expect(find.text('९ / १०'), findsOneWidget);
    await tap(tester, 'again');
    expect(find.byKey(const Key('quiz-question')), findsOneWidget);
  });

  testWidgets('teacher makes a test paper, changes a question and copies it', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    String question(int i) => tester
        .widgetList<Text>(
            find.descendant(of: find.byKey(Key('paper-question-$i')), matching: find.byType(Text)))
        .first
        .data!;

    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-exam');
    await tap(tester, 'paper-10');
    await tap(tester, 'marks-30');
    await tap(tester, 'make-paper');
    expect(find.text('पूर्णाङ्क: ३०'), findsOneWidget);

    // A question has no button when the paper already uses all of its kind.
    var i = 0;
    while (find.byKey(Key('swap-$i')).evaluate().isEmpty) {
      i++;
      expect(find.byKey(Key('paper-question-$i')), findsOneWidget);
    }
    final before = question(i);
    await tap(tester, 'swap-$i');
    expect(question(i), isNot(before));
    expect(find.text('पूर्णाङ्क: ३०'), findsOneWidget);

    await tap(tester, 'paper-in-english');
    expect(find.text('Full marks: 30'), findsOneWidget);
    await tap(tester, 'copy-paper');
    expect(copied, contains('Grade 10, Science'));
    expect(copied, contains(question(0)));
    expect(copied, isNot(contains('Answer key')));
    await tap(tester, 'copy-answers');
    expect(copied, contains('Answer key'));
  });

  testWidgets('a paper needs a unit, and says when there are too few questions', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-exam');
    await tap(tester, 'kind-quiz');
    await tap(tester, 'count-20');
    await tap(tester, 'all-units');
    expect(tester.widget<FilledButton>(find.byKey(const Key('make-paper'))).onPressed, isNull);
    await tap(tester, 'unit-4');
    await tap(tester, 'make-paper');
    expect(find.textContaining('मात्र प्रश्न छन्'), findsOneWidget);
    expect(find.textContaining('एकाइ ४'), findsWidgets);
    expect(find.textContaining('एकाइ ५'), findsNothing);
  });

  testWidgets('teacher opens the explanation of one topic', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notes');
    await tap(tester, 'unit-g9-science-7');
    expect(find.text('यसरी बुझाउनुहोस्'), findsNothing);
    await tap(tester, 'topic-3');
    expect(find.text('यसरी बुझाउनुहोस्'), findsOneWidget);
    expect(find.textContaining('F = ma'), findsWidgets);
    expect(find.textContaining('15 N'), findsOneWidget);
  });

  testWidgets('teacher opens exam practice for a language', (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-notes');
    await tap(tester, 'notes-10');
    await tap(tester, 'notes-Nepali');
    await tap(tester, 'unit-g10-nepali-9');
    expect(find.textContaining('SEE 2082'), findsWidgets);
    await tap(tester, 'exam-0');
    expect(find.textContaining('न्यायाधीशद्वारा फैसला लेखिन्छ'), findsOneWidget);
  });

  testWidgets('students have no way to the teaching notes', (tester) async {
    await open(tester);
    await demo(tester, 'demo-student');
    expect(find.textContaining('शैक्षिक नोट'), findsNothing);
    expect(find.byKey(const Key('tile-notes')), findsNothing);
  });

  testWidgets('the calendar starts at this month and stops at the known year',
      (tester) async {
    await open(tester);
    await demo(tester, 'demo-teacher');
    await tap(tester, 'tile-calendar');
    expect(find.text('पुस २०८३'), findsOneWidget);
    expect(find.text('३०'), findsOneWidget); // Poush 2083 has 30 days
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'next-month');
    }
    expect(find.text('चैत २०८३'), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('next-month'))).onPressed, isNull);
  });

  testWidgets('the welcome and home screens fit a small phone', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    await demo(tester, 'demo-teacher');
    expect(tester.takeException(), isNull);
  });
}
