import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/app.dart';
import 'package:shiksha_setu/core/app_state.dart';
import 'package:shiksha_setu/data/mock_backend.dart';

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

  testWidgets('teacher sees today and the current class', (tester) async {
    await open(tester);
    await tap(tester, 'demo-teacher');
    expect(find.text('नमस्ते, सरिता अधिकारी'), findsOneWidget);
    expect(find.text('बुधबार, १५ पुस २०८३'), findsOneWidget);
    expect(find.text('अहिले'), findsOneWidget);
  });

  testWidgets('student sees homework in English after switching', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('language-English')));
    await tester.pumpAndSettle();
    await tap(tester, 'demo-student');
    expect(find.textContaining('Due tomorrow'), findsOneWidget);
    expect(find.text('Wednesday, 15 Poush 2083'), findsOneWidget);
  });

  testWidgets('no classes are shown on the weekly holiday', (tester) async {
    await open(tester, at: DateTime.utc(2027, 1, 2, 5, 30)); // Saturday
    await tap(tester, 'demo-teacher');
    expect(find.text('आज कक्षा छैन। साप्ताहिक बिदा।'), findsOneWidget);
    expect(find.text('अहिले'), findsNothing);
  });

  testWidgets('empty and wrong sign-in details are explained', (tester) async {
    await open(tester);
    await tap(tester, 'sign-in');
    expect(find.text('यो विवरण चाहिन्छ'), findsNWidgets(3));
    await type(tester, 'school-code', 'NAMUNA01');
    await type(tester, 'login-id', 'T-014');
    await type(tester, 'password', 'wrong');
    await tap(tester, 'sign-in');
    expect(find.textContaining('विवरण मिलेन'), findsOneWidget);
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

    await tap(tester, 'demo-superAdmin');
    expect(find.text('परीक्षण विद्यालय'), findsOneWidget);
    await tap(tester, 'approve-30000003');
    expect(find.text('विद्यालय स्वीकृत भयो'), findsOneWidget);
    await tap(tester, 'close-approved');
    expect(find.text('परीक्षण विद्यालय'), findsNothing);
  });

  testWidgets('signing out returns to the sign-in screen', (tester) async {
    await open(tester);
    await tap(tester, 'demo-schoolAdmin');
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tap(tester, 'sign-out');
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
  });

  testWidgets('teacher drafts, edits and approves a plan for the class without one',
      (tester) async {
    await open(tester);
    await tap(tester, 'demo-teacher');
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

  testWidgets('leaving the editor with changes asks first', (tester) async {
    await open(tester);
    await tap(tester, 'demo-teacher');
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
    await tap(tester, 'demo-teacher');
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    final plan = find.textContaining('ध्वनि');
    expect(plan, findsOneWidget);
    await tester.tap(plan);
    await tester.pumpAndSettle();
    await tap(tester, 'delete-plan');
    await tap(tester, 'dialog-yes');
    expect(find.textContaining('ध्वनि'), findsNothing);
  });

  Future<void> switchTo(WidgetTester tester, String demo) async {
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tap(tester, 'sign-out');
    await tap(tester, demo);
  }

  testWidgets('homework goes from student to teacher and back', (tester) async {
    await open(tester);
    await tap(tester, 'demo-student');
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
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await switchTo(tester, 'demo-student');
    await tap(tester, 'homework-inertia');
    expect(find.text('दुई उदाहरण थप्नुहोस्'), findsOneWidget);
    expect(find.text('मेरो उत्तर'), findsOneWidget);
  });

  testWidgets('teacher sets homework for a class', (tester) async {
    await open(tester);
    await tap(tester, 'demo-teacher');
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
    await tap(tester, 'demo-student');
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await tester.pumpAndSettle();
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
}
