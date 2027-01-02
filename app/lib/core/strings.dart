import 'package:flutter/widgets.dart';

import '../data/curriculum.dart';
import '../data/grading.dart';
import '../data/models.dart';
import 'app_state.dart';
import 'bs_date.dart';

/// Every sentence the app shows, Nepali and English side by side.
class S {
  const S(this.ne);

  factory S.of(BuildContext context) => S(AppScope.of(context).isNepali);

  final bool ne;

  String _t(String nepali, String english) => ne ? nepali : english;

  /// Digits in the script of the chosen language.
  String n(Object value) => ne ? toNepaliDigits('$value') : '$value';

  // Sign in
  String get schoolCode => _t('विद्यालय कोड', 'School code');
  String get loginId => _t('परिचय नम्बर', 'ID number');
  String get password => _t('पासवर्ड वा पिन', 'Password or PIN');
  String get signIn => _t('साइन इन गर्नुहोस्', 'Sign in');
  String get wrongDetails => _t(
      'विवरण मिलेन। विद्यालय कोड, परिचय नम्बर र पासवर्ड फेरि जाँच्नुहोस्।',
      'Those details do not match. Check the school code, ID number and password.');
  String get noConnection => _t(
      'जडान हुन सकेन। इन्टरनेट जाँचेर फेरि प्रयास गर्नुहोस्।',
      'Could not connect. Check your internet and try again.');
  String get tryAgain => _t('फेरि प्रयास गर्नुहोस्', 'Try again');

  // Registration
  String get registration => _t('विद्यालय दर्ता', 'School registration');
  String get schoolDetails =>
      _t('चरण १ / २: विद्यालयको विवरण', 'Step 1 of 2: School details');
  String get headDetails =>
      _t('चरण २ / २: प्रशासकको विवरण', 'Step 2 of 2: Administrator details');
  String get community => _t('सामुदायिक', 'Community');
  String get private => _t('निजी', 'Private');
  String kind(SchoolKind k) => k == SchoolKind.community ? community : private;
  String get nameNe => _t('विद्यालयको नाम (नेपाली)', 'School name (Nepali)');
  String get nameEn => _t('विद्यालयको नाम (अंग्रेजी)', 'School name (English)');
  String get iemis => _t('IEMIS कोड', 'IEMIS code');
  String get province => _t('प्रदेश', 'Province');
  String get district => _t('जिल्ला', 'District');
  String get municipality =>
      _t('नगरपालिका / गाउँपालिका', 'Municipality / rural municipality');
  String get ward => _t('वडा नम्बर', 'Ward number');
  String get headName => _t('प्रशासकको पूरा नाम', "Administrator's full name");
  String get phone => _t('फोन नम्बर', 'Phone number');
  String get newPassword =>
      _t('नयाँ पासवर्ड (कम्तीमा ८ अक्षर)', 'New password (at least 8 characters)');
  String get next => _t('अर्को', 'Next');
  String get back => _t('पछाडि', 'Back');
  String get submitRegistration => _t('दर्ता पठाउनुहोस्', 'Send registration');
  String get approvalNotice => _t(
      'सुपर प्रशासकले IEMIS कोड र विद्यालयको विवरण जाँचेपछि मात्र विद्यालय सक्रिय हुन्छ।',
      'The school becomes active only after a super administrator checks its IEMIS code and details.');
  String get sentTitle => _t('दर्ता पठाइयो', 'Registration sent');
  String get sentBody => _t(
      'स्वीकृत भएपछि विद्यालय कोड र परिचय नम्बर फोनमा पठाइनेछ।',
      'After approval, the school code and your ID number will be sent to your phone.');
  String get done => _t('ठीक छ', 'Done');
  String get needed => _t('यो विवरण चाहिन्छ', 'This is needed');
  String get badIemis => _t('६ देखि १२ अङ्क लेख्नुहोस्', 'Enter 6 to 12 digits');
  String get badPhone => _t('७ देखि १० अङ्क लेख्नुहोस्', 'Enter 7 to 10 digits');
  String get badWard => _t('१ देखि ४० सम्मको अङ्क लेख्नुहोस्', 'Enter a number from 1 to 40');
  String get badPassword => _t('कम्तीमा ८ अक्षर चाहिन्छ', 'Use at least 8 characters');
  String get duplicateSchool => _t(
      'यो IEMIS कोडको विद्यालय पहिले नै दर्ता वा जाँचमा छ।',
      'A school with this IEMIS code is already registered or being checked.');

  // Shared
  String get home => _t('गृह', 'Home');
  String get profile => _t('प्रोफाइल', 'Profile');
  String get language => _t('भाषा', 'Language');
  String get school => _t('विद्यालय', 'School');
  String get signOut => _t('साइन आउट', 'Sign out');
  String get noClasses => _t('आज कक्षा छैन। साप्ताहिक बिदा।',
      'No classes today. Weekly holiday.');
  String hello(String name) => _t('नमस्ते, $name', 'Namaste, $name');
  String className(int grade, String section) =>
      _t('कक्षा ${n(grade)} $section', 'Grade $grade $section').trim();
  String role(AppRole r) => switch (r) {
        AppRole.superAdmin => _t('सुपर प्रशासक', 'Super administrator'),
        AppRole.schoolAdmin => _t('विद्यालय प्रशासक', 'School administrator'),
        AppRole.teacher => _t('शिक्षक', 'Teacher'),
        AppRole.student => _t('विद्यार्थी', 'Student'),
        AppRole.parent => _t('अभिभावक', 'Parent'),
      };

  // Teacher and student
  String get todaysClasses => _t('आजका कक्षा', "Today's classes");
  String get now => _t('अहिले', 'Now');
  String get finished => _t('सकियो', 'Finished');
  String get planReady => _t('पाठ योजना तयार छ', 'Lesson plan ready');
  String get planMissing => _t('पाठ योजना तयार छैन', 'No lesson plan yet');
  String get homework => _t('गृहकार्य', 'Homework');
  String get noHomework => _t('अहिले बुझाउन बाँकी गृहकार्य छैन।',
      'You have no homework to hand in right now.');
  String dueIn(int days) => switch (days) {
        < 0 => _t('म्याद सकियो', 'Overdue'),
        0 => _t('आज बुझाउने', 'Due today'),
        1 => _t('भोलि बुझाउने', 'Due tomorrow'),
        _ => _t('${n(days)} दिनमा बुझाउने', 'Due in $days days'),
      };
  String room(String r) => _t('कोठा ${n(r)}', 'Room $r');
  String get resources => _t('पढ्ने सामग्री', 'Learning materials');
  String sizeMb(int mb) => '${n(mb)} MB';

  // Welcome
  String get connecting => _t('शिक्षक, विद्यार्थी र ज्ञान जोड्दै',
      'Connecting Teachers, Students and Knowledge');
  String get featurePlan => _t('योजना\nशिक्षण', 'Plan\nTeach');
  String get featureLearn => _t('सिकाइ\nअभ्यास', 'Learn\nPractice');
  String get featureTrack => _t('प्रगति\nहेर्ने', 'Track\nProgress');
  String get featureOrganise => _t('व्यवस्थित\nरहने', 'Stay\nOrganized');
  String get login => _t('लगइन', 'Login');
  String get createSchool => _t('विद्यालय खाता बनाउनुहोस्', 'Create School Account');
  String get exploreGuest => _t('पाहुनाको रूपमा हेर्नुहोस्', 'Explore as Guest');
  String get exploreAs => _t('कसको रूपमा हेर्ने?', 'Look around as');
  String get exploreNote => _t('यी नमुना खाता हुन्। नाम र विवरण काल्पनिक हुन्।',
      'These are sample accounts. Names and details are made up.');

  // Teaching notes
  String get teachingNotes => _t('शैक्षिक नोट', 'Teaching notes');
  String get teachersOnly => _t(
      'यो पाना शिक्षकले मात्र देख्छन्। विद्यार्थीको एपमा देखिँदैन।',
      'Only teachers see this page. It is not shown to students.');
  String get checkNotes => _t(
      'यी नोट सरकारी होइनन्। पढाउनुअघि पाठ्यपुस्तकसँग मिलाएर हेर्नुहोस्।',
      'These notes are not official. Check them against the textbook before you teach.');
  String get chooseUnit => _t('एकाइ छान्नुहोस्', 'Choose a unit');
  String get mainPoints => _t('मुख्य बुँदा', 'Main points');
  String get topicByTopic => _t('हरेक विषय कसरी बुझाउने', 'How to explain each topic');
  String get tapTopic => _t('व्याख्या हेर्न विषय छुनुहोस्।', 'Tap a topic to see how to explain it.');
  String get howToExplain => _t('यसरी बुझाउनुहोस्', 'Explain it like this');
  String get exampleActivity => _t('उदाहरण वा क्रियाकलाप', 'Example or activity');
  String get questionsAnswers => _t('प्रश्न र उत्तर', 'Questions and answers');
  String get tapForAnswer => _t('उत्तर हेर्न प्रश्न छुनुहोस्।', 'Tap a question to see its answer.');
  String get examPractice => _t('परीक्षा अभ्यास', 'Exam practice');
  String get examPracticeNote => _t(
      'यी प्रश्न हामीले परीक्षाको शैलीमा लेखेका हौँ, पुराना प्रश्नपत्रबाट सारिएका होइनन्। कोष्ठकको अङ्क हरेक चरणको अङ्क हो।',
      'We wrote these in the style of the exams. They are not copied from past papers. Numbers in brackets are the marks for each step.');
  String marks(int m) => _t('${n(m)} अङ्क', m == 1 ? '1 mark' : '$m marks');
  String cameIn(String papers) => _t('यो विषय आएको: $papers', 'This topic came in: $papers');
  String get examSources => _t('पुराना प्रश्नपत्र हेर्न:', 'See past papers at:');
  String get myNotes => _t('मेरा नोट', 'My notes');
  String get noReadyNotes => _t(
      'यो एकाइको तयार नोट अझै छैन। तपाईं आफ्नो नोट थप्न सक्नुहुन्छ।',
      'There are no ready notes for this unit yet. You can add your own.');
  String get addNote => _t('नोट थप्नुहोस्', 'Add a note');
  String get addQuestion => _t('प्रश्न र उत्तर थप्नुहोस्', 'Add a question and answer');
  String get editNote => _t('नोट सच्याउनुहोस्', 'Edit note');
  String get noteText => _t('नोट', 'Note');
  String get question => _t('प्रश्न', 'Question');
  String get answer => _t('उत्तर', 'Answer');
  String get deleteNoteQuestion => _t('यो नोट हटाउने? यसलाई फिर्ता ल्याउन सकिँदैन।',
      'Delete this note? This cannot be undone.');

  // Exam and quiz
  String get examAndQuiz => _t('परीक्षा र क्विज', 'Exam and quiz');
  String get testPaper => _t('परीक्षा', 'Test paper');
  String get quickQuiz => _t('छोटो क्विज', 'Quick quiz');
  String get testPaperNote => _t('परीक्षा शैलीका प्रश्न, अङ्क र उत्तर कुञ्जीसहित।',
      'Exam-style questions with marks and an answer key.');
  String get quickQuizNote => _t('छोटा प्रश्न, हरेकको एक अङ्क। पाठ सकिएपछि कक्षामा सोध्न मिल्छ।',
      'Short questions, one mark each. Good for the end of a lesson.');
  String get fullMarks => _t('पूर्णाङ्क', 'Full marks');
  String get howManyQuestions => _t('कति ओटा प्रश्न?', 'How many questions?');
  String get chooseUnits => _t('कुन कुन एकाइ?', 'Which units?');
  String get allUnits => _t('सबै एकाइ', 'All units');
  String get chooseOneUnit =>
      _t('कम्तीमा एउटा एकाइ छान्नुहोस्।', 'Choose at least one unit.');
  String marksAvailable(int m) => _t('छानिएका एकाइमा जम्मा ${n(m)} अङ्कका प्रश्न छन्।',
      'The units you chose have questions worth $m marks in all.');
  String questionsAvailable(int c) => _t('छानिएका एकाइमा जम्मा ${n(c)} ओटा प्रश्न छन्।',
      'The units you chose have $c questions in all.');
  String get makePaper => _t('परीक्षा बनाउनुहोस्', 'Make the test paper');
  String get makeQuiz => _t('क्विज बनाउनुहोस्', 'Make the quiz');
  String fewerMarks(int m, int target) => _t(
      'यी प्रश्नबाट ${n(target)} अङ्क ठ्याक्कै मिलेन, त्यसैले ${n(m)} अङ्कको बन्यो। थप एकाइ वा अर्को पूर्णाङ्क छान्न सक्नुहुन्छ।',
      'These questions do not add up to $target marks, so this paper has $m. You can choose more units or different full marks.');
  String fewerQuestions(int c) => _t(
      'छानिएका एकाइमा ${n(c)} ओटा मात्र प्रश्न छन्। बढी चाहिए थप एकाइ छान्नुहोस्।',
      'The units you chose have only $c questions. Choose more units for a longer quiz.');
  String get paperLanguage => _t('प्रश्नको भाषा', 'Language of the questions');
  String get showAnswers => _t('उत्तर देखाउनुहोस्', 'Show answers');
  String unitNumber(int u) => _t('एकाइ ${n(u)}', 'Unit $u');
  String get changeQuestion => _t('अर्को प्रश्न', 'Change');
  String get copyPaper => _t('प्रश्नपत्र कपी गर्नुहोस्', 'Copy the questions');
  String get copyAnswers => _t('उत्तर कुञ्जी कपी गर्नुहोस्', 'Copy the answer key');
  String get newQuestions => _t('सबै प्रश्न फेर्नुहोस्', 'Choose new questions');
  String get paperCopied =>
      _t('प्रश्न कपी भयो। अब अर्को एपमा टाँस्नुहोस्।', 'Questions copied. Now paste them in another app.');
  String get answersCopied =>
      _t('उत्तर कपी भयो। अब अर्को एपमा टाँस्नुहोस्।', 'Answers copied. Now paste them in another app.');
  String get cannotCopy => _t('कपी भएन। फेरि प्रयास गर्नुहोस्।', 'Could not copy. Please try again.');
  String get answerKey => _t('उत्तर कुञ्जी', 'Answer key');
  String get time => _t('समय', 'Time');
  String get studentName => _t('नाम', 'Name');
  String get roll => _t('क्रमाङ्क', 'Roll no.');
  String get paperNote => _t(
      'छाप्न: कपी गरी Word, Google Docs वा Notes मा टाँस्नुहोस्। यो प्रश्नपत्र एपमा सुरक्षित हुँदैन। विद्यार्थीलाई दिनुअघि प्रश्न र उत्तर जाँच्नुहोस्।',
      'To print: copy, then paste into Word, Google Docs or Notes. The paper is not saved in the app. Check the questions and answers before giving them to students.');

  // Notices
  String get notices => _t('सूचना र अपडेट', 'Notices and updates');
  String get noNotices => _t('अहिले कुनै सूचना छैन।', 'No notices yet.');
  String get writeNotice => _t('सूचना लेख्नुहोस्', 'Write a notice');
  String get whoReads => _t('कसका लागि?', 'Who is it for?');
  String audience(NoticeAudience a) => switch (a) {
        NoticeAudience.everyone => _t('सबैका लागि', 'Everyone'),
        NoticeAudience.teachers => _t('शिक्षक मात्र', 'Teachers only'),
        NoticeAudience.students => _t('विद्यार्थी मात्र', 'Students only'),
      };
  String get noticeTitle => _t('शीर्षक', 'Title');
  String get noticeText => _t('सूचना', 'Notice');
  String get postNotice => _t('सूचना पठाउनुहोस्', 'Post the notice');
  String get deleteNoticeQuestion => _t('यो सूचना हटाउने? यो सबैको एपबाट हट्छ।',
      'Delete this notice? It will be removed for everyone.');
  String get newTag => _t('नयाँ', 'New');
  String tooLong(int m) =>
      _t('${n(m)} अक्षरभन्दा छोटो बनाउनुहोस्।', 'Please keep this under $m characters.');

  // Tests and results
  String get noTaughtClass => _t('तपाईंलाई अहिले कुनै कक्षा दिइएको छैन।',
      'You have not been given a class yet.');
  String get testMarks => _t('परीक्षाको अङ्क', 'Test marks');
  String get enterMarks => _t('अङ्क राख्नुहोस्', 'Enter marks');
  String get changeMarks => _t('अङ्क सच्याउनुहोस्', 'Change marks');
  String get testDay => _t('परीक्षा कहिले भयो?', 'When was the test?');
  String get testTitle => _t('परीक्षाको नाम', 'Name of the test');
  String get marksGot => _t('प्राप्ताङ्क', 'Marks');
  String get absent => _t('अनुपस्थित', 'Absent');
  String numberBetween(int low, int high) =>
      _t('${n(low)} देखि ${n(high)} सम्मको अङ्क लेख्नुहोस्', 'Write a number from $low to $high');
  String get checkMarks => _t('माथि रातो देखिएको ठाउँ मिलाउनुहोस्।',
      'Please check the places shown in red above.');
  String get publish => _t('देखाउनुहोस्', 'Publish');
  String get publishMarks => _t('अभिभावक र विद्यार्थीलाई देखाउनुहोस्', 'Show to parents and students');
  String get publishQuestion => _t(
      'यी अङ्क देखाउने? हरेक विद्यार्थी र अभिभावकले आफ्नो मात्र नतिजा देख्नेछन्।',
      'Show these marks? Each student and parent will see only their own result.');
  String get published => _t('देखाइएको', 'Published');
  String get notPublished => _t('मस्यौदा', 'Draft');
  String get deleteTestQuestion => _t('यो परीक्षा र यसका सबै अङ्क हटाउने?',
      'Delete this test and all its marks?');
  String get marksNote => _t(
      'एक अभिभावकले अर्को विद्यार्थीको अङ्क देख्दैनन्। मस्यौदा तपाईंले मात्र देख्नुहुन्छ।',
      'Parents never see the marks of other students. Only you can see a draft.');
  String marksOf(double marks, int full) => '${n(markText(marks))} / ${n(full)}';
  String percent(double p) => '${n(markText(p))}%';
  String get whichExam => _t('कुन परीक्षा?', 'Which exam?');
  String exam(ExamKind e) => switch (e) {
        ExamKind.classTest => _t('कक्षा परीक्षा', 'Class test'),
        ExamKind.firstTerminal => _t('पहिलो त्रैमासिक परीक्षा', 'First terminal exam'),
        ExamKind.secondTerminal => _t('दोस्रो त्रैमासिक परीक्षा', 'Second terminal exam'),
        ExamKind.thirdTerminal => _t('तेस्रो त्रैमासिक परीक्षा', 'Third terminal exam'),
        ExamKind.annual => _t('वार्षिक परीक्षा', 'Annual exam'),
      };
  String testName(ExamKind e, String title) => e == ExamKind.classTest ? title : exam(e);
  String get examExists => _t(
      'यो कक्षा र विषयमा यो परीक्षा पहिले नै छ। सूचीबाट त्यही खोल्नुहोस्।',
      'This class already has this exam in this subject. Open it from the list instead.');
  String points(double p) => _t('ग्रेड ${n(p.toStringAsFixed(1))}', 'GP ${p.toStringAsFixed(1)}');
  String get marksheet => _t('लब्धाङ्कपत्र', 'Marksheet');
  String get marksheets => _t('लब्धाङ्कपत्र', 'Marksheets');
  String get marksheetsDetail =>
      _t('हरेक विद्यार्थीको ग्रेड र GPA', 'Grades and GPA of each student');
  String openMarksheet(String exam) => _t('लब्धाङ्कपत्र: $exam', 'Marksheet: $exam');
  String get noStudents => _t('अहिले कुनै विद्यार्थी छैन।', 'No students yet.');
  String get subjectWord => _t('विषय', 'Subject');
  String get creditHour => _t('क्रेडिट घण्टा', 'Credit hours');
  String get gradeWord => _t('ग्रेड', 'Grade');
  String get gradePoint => _t('ग्रेड पोइन्ट', 'Grade point');
  String get gpa => 'GPA';
  String gpaWaits(String subjects) => _t('GPA पछि देखिनेछ। अङ्क बाँकी विषय: $subjects',
      'GPA will show when all marks are in. Still waiting for: $subjects');
  String get noGpa => _t('GPA छैन: कुनै विषयमा NG वा अनुपस्थित छ।',
      'No GPA: one or more subjects are NG or absent.');
  String get notGradedMeans => _t(
      'NG को अर्थ "अवर्गीकृत" हो: ३५% भन्दा कम। यस विषयमा थप सहयोग चाहिन्छ।',
      'NG means "Not Graded": below 35%. The student needs more help in this subject.');
  String get gradeKey => [
        for (final g in Grade.values)
          g == Grade.notGraded
              ? _t('NG: ${n(35)}% भन्दा कम', 'NG: below 35%')
              : '${g.letter}: ${n(g.from)}%+ (${n(g.point!.toStringAsFixed(1))})',
      ].join('   ');
  String get classTeacher => _t('कक्षा शिक्षक', 'Class teacher');
  String get principal => _t('प्रधानाध्यापक', 'Principal');
  String get sampleOnly => _t('नमुना मात्र', 'SAMPLE ONLY');
  String get notCertificate => _t(
      'यो विद्यालयको आन्तरिक परीक्षाको नतिजा हो। यो SEE वा NEB को प्रमाणपत्र होइन।',
      'This is a result of a school exam. It is not an SEE or NEB certificate.');
  String get saveMarksheet => _t('तस्बिर बनाएर राख्नुहोस् वा पठाउनुहोस्', 'Save or share as a picture');
  String get saveMarksheetNote => _t(
      'तस्बिर छाप्न वा WhatsApp मा पठाउन मिल्छ। यसमा विद्यार्थीको नतिजा छ, त्यसैले परिवारबाहिर नपठाउनुहोस्।',
      'You can print the picture or send it on WhatsApp. It shows a student\'s marks, so please share it only with the family.');
  String get cannotSave => _t('तस्बिर बनेन। फेरि प्रयास गर्नुहोस्।', 'Could not make the picture. Please try again.');
  String get myResults => _t('मेरो नतिजा र हाजिरी', 'My results and attendance');
  String get myResultsDetail => _t('परीक्षाका अङ्क, ग्रेड र विद्यालय आएका दिन', 'Marks, grades and days at school');
  String get noResults => _t('अहिले कुनै नतिजा छैन।', 'No results yet.');
  String get myChildren => _t('मेरा बालबालिका', 'My children');
  String get noChildren => _t(
      'तपाईंको खातामा बालबालिका जोडिएका छैनन्। विद्यालयलाई सम्पर्क गर्नुहोस्।',
      'No child is linked to your account yet. Please contact the school.');
  String resultsFor(String name) => _t('$name को नतिजा', 'Results of $name');
  String get askTeacherAboutMarks => _t(
      'अङ्कबारे प्रश्न भए विद्यालयमा विषय शिक्षकसँग कुरा गर्नुहोस्।',
      'If you have a question about a mark, please talk to the subject teacher at school.');

  // Attendance
  String get attendance => _t('हाजिरी', 'Attendance');
  String get attendanceDetail => _t('हरेक कक्षामा कति आए', 'How many came in each class');
  String get takeAttendance => _t('हाजिरी लिनुहोस्', 'Take attendance');
  String attendanceTask(int left) => left == 0
      ? _t('आजको हाजिरी लिइयो', "Today's attendance is done")
      : _t('${n(left)} कक्षाको हाजिरी लिनुहोस्',
          'Take attendance for $left ${left == 1 ? 'class' : 'classes'}');
  String get whichDay => _t('कुन दिन?', 'Which day?');
  String presence(Presence p) => switch (p) {
        Presence.present => _t('उपस्थित', 'Present'),
        Presence.absent => absent,
        Presence.leave => _t('बिदा', 'On leave'),
      };
  String presentOf(int present, int all) =>
      _t('${n(all)} मध्ये ${n(present)} उपस्थित', 'Present $present of $all');
  String get attendanceTaken =>
      _t('यो दिनको हाजिरी लिइसकियो। सच्याउन सक्नुहुन्छ।', 'Already taken for this day. You can correct it.');
  String get attendanceNotTaken => _t(
      'यो दिनको हाजिरी लिइएको छैन। नआएका विद्यार्थीमात्र बदल्नुहोस्, अनि सुरक्षित गर्नुहोस्।',
      'Not taken yet. Change only the students who are away, then save.');
  String get saveAttendance => _t('हाजिरी सुरक्षित गर्नुहोस्', 'Save attendance');
  String get attendanceSaved => _t('हाजिरी सुरक्षित भयो।', 'Attendance saved.');
  String get attendanceNote => _t(
      'कक्षाको हाजिरी दिनमा एक पटक हो। त्यस कक्षाका जुनसुकै शिक्षकले लिन वा ७ दिनभित्र सच्याउन सक्छन्। हरेक अभिभावकले आफ्नो बालबालिकाको मात्र देख्छन्।',
      'A class has one attendance a day. Any teacher of the class can take it, or correct it within 7 days. Each parent sees only their own child.');
  String get noAttendance => _t('अहिले हाजिरी छैन।', 'No attendance yet.');
  String get notTaken => _t('लिइएको छैन', 'Not taken');
  String get lowAttendance => _t(
      'हाजिरी ७५% भन्दा कम छ। अन्तिम परीक्षाका लागि ७५% चाहिन्छ। विद्यालयसँग कुरा गर्नुहोस्।',
      'Attendance is below 75%. The final exam needs 75%. Please talk to the school.');
  String get results => _t('नतिजा', 'Results');

  // Subjects of the school
  String get subjects => _t('विषय', 'Subjects');
  String get subjectsDetail =>
      _t('हरेक कक्षाका विषय थप्नुहोस् वा हटाउनुहोस्', 'Add or remove the subjects of each class');
  String get addSubject => _t('विषय थप्नुहोस्', 'Add a subject');
  String get subjectInNepali => _t('विषयको नाम (नेपालीमा)', 'Subject name in Nepali');
  String get subjectInEnglish => _t('विषयको नाम (अङ्ग्रेजीमा)', 'Subject name in English');
  String creditHoursOf(int c) => _t('${n(c)} क्रेडिट घण्टा', c == 1 ? '1 credit hour' : '$c credit hours');
  String get optional => _t('ऐच्छिक विषय', 'Optional subject');
  String get optionalDetail =>
      _t('सबै विद्यार्थीले नपढ्ने विषय', 'Only some students take it');
  String get whoTeaches => _t('कसले पढाउनुहुन्छ?', 'Who teaches it?');
  String get decideLater => _t('पछि छान्ने', 'Decide later');
  String get subjectExists =>
      _t('यो कक्षामा यो विषय पहिले नै छ।', 'This class already has this subject.');
  String get subjectHasMarks => _t('यो विषयमा अङ्क छन्, त्यसैले हटाउन मिल्दैन।',
      'This subject already has marks, so it cannot be removed.');
  String removeSubjectQuestion(String name) =>
      _t('$name यो कक्षाबाट हटाउने?', 'Remove $name from this class?');
  String get newSubjectNote => _t(
      'विषय थपेपछि लब्धाङ्कपत्रको GPA त्यसको अङ्क नआएसम्म देखिँदैन। ऐच्छिक विषयले GPA रोक्दैन।',
      'After you add a subject, the GPA on marksheets waits for its marks. An optional subject does not hold it back.');
  String get optionalMarks => _t('ऐच्छिक विषय: नपढ्ने विद्यार्थीको ठाउँ खाली छोड्नुहोस्।',
      'Optional subject: leave the box empty for students who do not take it.');

  // Real accounts
  String get connectedSoFar => _t(
      'यो वास्तविक खाता हो। सूचना सुरक्षित हुन्छन्। अरू सुविधा अहिले जोडिँदै छन्, ती पाहुनाको रूपमा हेर्न सकिन्छ।',
      'This is a real account. Notices are saved. The other features are still being connected, and you can see them with Explore as Guest.');
  String get registrationSample => _t(
      'यो फाराम अहिले नमुना मात्र हो। विवरण कतै पठाइँदैन, त्यसैले वास्तविक विवरण नलेख्नुहोस्।',
      'This form is only a sample for now. Nothing is sent, so please do not enter real details.');

  // Riddles and general knowledge
  String get funLearning => _t('रमाइलो सिकाइ', 'Fun learning');
  String get riddles => _t('गाउँखाने कथा', 'Gaukhane Katha (riddles)');
  String get riddlesDetail => _t('सोच्नुहोस्, उत्तर दिनुहोस्, नआए गाउँ दिनुहोस्', 'Think, answer, or give a village');
  String get generalKnowledge => _t('सामान्य ज्ञान', 'General knowledge');
  String get gkDetail => _t('पढ्नुहोस् र क्विज खेल्नुहोस्', 'Learn and play a quiz');
  String questionOf(int i, int all) => _t('${n(all)} मध्ये ${n(i)}', '$i of $all');
  String riddleScore(int solved, int villages) => _t(
      'मिलेको: ${n(solved)}   गाउँ दिएको: ${n(villages)}', 'Solved: $solved   Villages given: $villages');
  String get oldRiddles => _t('पुराना कथा', 'Old riddles');
  String get newRiddles => _t('नयाँ कथा', 'New riddles');
  String get riddlesInNepali => 'Most of the new riddles are in Nepali only.';
  String get seeAnswer => _t('उत्तर हेर्नुहोस्', 'See the answer');
  String get iKnewIt => _t('मैले मिलाएँ', 'I got it right');
  String get giveVillage => _t('मिलेन, गाउँ दिएँ', 'I did not, I give a village');
  String get riddlesDone => _t('वाह! यो पटकका गाउँखाने कथा सकिए।', 'Well done! You have finished this round.');
  String get riddlesNote => _t(
      'साथी वा परिवारसँग खेल्नुहोस्: एक जनाले पढ्ने, अर्कोले उत्तर दिने। उत्तर नआए एउटा गाउँको नाम दिनुपर्छ।',
      'Play with friends or family: one reads, the other answers. If you cannot answer, you give the name of a village.');
  String get playAgain => _t('फेरि खेल्नुहोस्', 'Play again');
  String get gkTopic => _t('विषय छान्नुहोस्', 'Choose a topic');
  String get allTopics => _t('सबै', 'All');
  String startQuiz(int count) => _t('${n(count)} प्रश्नको क्विज खेल्नुहोस्', 'Play a quiz of $count questions');
  String learnFirst(int count) =>
      _t('पहिले पढ्नुहोस् (${n(count)} प्रश्न)', 'Learn first ($count questions)');
  String get healthNote => _t(
      'यो विद्यालयको सिकाइका लागि हो। बिरामी हुँदा स्वास्थ्यकर्मीलाई भेट्नुहोस्।',
      'This is for learning at school. If you are ill, see a health worker.');
  String get quiz => _t('क्विज', 'Quiz');
  String right(int c) => _t('मिलेको: ${n(c)}', 'Right: $c');
  String get correct => _t('ठिक!', 'Correct!');
  String notQuite(String answer) => _t('मिलेन। सही उत्तर: $answer।', 'Not quite. The answer is $answer.');
  String quizPraise(int score, int all) => score * 10 >= all * 8
      ? _t('धेरै राम्रो!', 'Very good!')
      : score * 10 >= all * 5
          ? _t('राम्रो! अझै अभ्यास गर्नुहोस्।', 'Good! Keep practising.')
          : _t('एक पटक पढेर फेरि खेल्नुहोस्।', 'Read the cards once and try again.');
  String get backToLearning => _t('पढ्न फर्कनुहोस्', 'Back to learning');

  // Textbooks
  String get textbooks => _t('पाठ्यपुस्तक', 'Textbooks');
  String get textbooksDetail => _t('कक्षा ८, ९ र १० का सरकारी किताब', 'Official books for Classes 8, 9 and 10');
  String get textbooksNote => _t(
      'यी किताब पाठ्यक्रम विकास केन्द्रको सरकारी वेबसाइटबाट खुल्छन्। इन्टरनेट चाहिन्छ। फाइल ठूला छन्, खुल्न केही समय लाग्न सक्छ।',
      'These books open from the Curriculum Development Centre’s government website. You need internet. The files are large and can take a while to open.');
  String bookLanguage(bool nepali) =>
      nepali ? _t('नेपाली भाषामा', 'In Nepali') : _t('अङ्ग्रेजी भाषामा', 'In English');
  String pages(int count) => _t('${n(count)} पृष्ठ', '$count pages');
  String get cannotOpen => _t('किताब खुलेन। इन्टरनेट जाँचेर फेरि प्रयास गर्नुहोस्।',
      'The book did not open. Check your internet and try again.');

  // Home design
  String get menu => _t('मेनु', 'Menu');
  String get classes => _t('कक्षाहरू', 'Classes');
  String get messages => _t('सन्देश', 'Messages');
  String get calendar => _t('पात्रो', 'Calendar');
  String get reports => _t('प्रतिवेदन', 'Reports');
  String get soon => _t('छिट्टै', 'Soon');
  String comingSoon(String what) =>
      _t('$what पछि थपिनेछ।', '$what will be added later.');
  String get prepareTitle => _t('आजको कक्षा तयारी', "Today's class preparation");
  String get prepareBody => _t('पाठ योजना, गृहकार्य र कक्षा गतिविधि सजिलै बनाउनुहोस्।',
      'Make lesson plans, homework and class activities easily.');
  String get todaysTasks => _t('आजका कार्यहरू', "Today's tasks");
  String get viewAll => _t('सबै हेर्नुहोस्', 'View all');
  String makePlanFor(String lesson) =>
      _t('$lesson: पाठ योजना बनाउने', '$lesson: make a lesson plan');
  String get plansReady => _t('आजका पाठ योजना तयार', "Today's lesson plans are ready");
  String checkHomework(int c) => c == 0
      ? _t('गृहकार्य जाँचिसकियो', 'Homework is checked')
      : _t('${n(c)} गृहकार्य जाँचेर प्रतिक्रिया दिने', 'Check $c homework and give feedback');
  String answerQuestions(int c) => c == 0
      ? _t('सबै प्रश्नको उत्तर दिइयो', 'All questions are answered')
      : _t('विद्यार्थीका ${n(c)} प्रश्नको उत्तर दिने',
          c == 1 ? 'Answer 1 student question' : 'Answer $c student questions');
  String monthName(int year, int month) => '${(ne ? _bsNe : _bsEn)[month - 1]} ${n(year)}';
  String get previousMonth => _t('अघिल्लो महिना', 'Previous month');
  String get nextMonth => _t('अर्को महिना', 'Next month');
  String get noCalendar => _t('यो वर्षको पात्रो अझै थपिएको छैन।',
      'The calendar for this year has not been added yet.');
  String get calendarNote => _t(
      'रातो दिन साप्ताहिक बिदा हुन्। राष्ट्रिय बिदा सरकारी सूचना जाँचेपछि थपिनेछ।',
      'Red days are weekly holidays. National holidays will be added once checked against an official notice.');
  String get homeworkToReview => _t('गृहकार्य जाँच', 'Homework to review');
  String get handInReport => _t('गृहकार्य बुझाएको', 'Homework handed in');

  // Lesson plans
  String get plans => _t('पाठ योजना', 'Lesson plans');
  String get newPlan => _t('नयाँ पाठ योजना', 'New lesson plan');
  String get noPlans => _t('अहिलेसम्म पाठ योजना छैन। नयाँ बनाएर सुरु गर्नुहोस्।',
      'No lesson plans yet. Create one to begin.');
  String get drafts => _t('जाँच्न बाँकी मस्यौदा', 'Drafts to check');
  String get approvedPlans => _t('स्वीकृत योजना', 'Approved plans');
  String get chooseClass => _t('कक्षा', 'Class');
  String get chooseSubject => _t('विषय', 'Subject');
  String get choosePlanKind => _t('कस्तो योजना?', 'What kind of plan?');
  String get chooseTopic => _t('एकाइ', 'Unit');
  String hours(int h) => _t('${n(h)} घण्टा', '$h hours');
  String topicName(CurriculumTopic t) =>
      '${n(t.number)}. ${_t(t.titleNe, t.title)} (${hours(t.hours)})';
  String yearlyGoal(int units, int total) => _t(
      'वर्षभरिमा ${n(units)} एकाइ र ${n(total)} कार्यघण्टा पूरा गर्ने।',
      'Complete $units units and $total teaching hours in the year.');

  /// For example: Suggested: weeks 1–2, Baisakh.
  String teachingWeeks(WeekSpan w) {
    final months = ne ? _bsNe : _bsEn;
    final first = months[w.firstMonth - 1], last = months[w.lastMonth - 1];
    final when = first == last ? first : '$first–$last';
    if (w.first == w.last) {
      return _t('सुझाव: हप्ता ${n(w.first)}, $when', 'Suggested: week ${w.first}, $when');
    }
    return _t('सुझाव: हप्ता ${n(w.first)}–${n(w.last)}, $when',
        'Suggested: weeks ${w.first}–${w.last}, $when');
  }
  String get choosePart => _t('एकाइको कुन भाग?', 'Which part of the unit?');
  String get chooseDay => _t('कहिले पढाउने?', 'When will you teach it?');
  String get chooseWeek => _t('कहिलेदेखि सुरु?', 'Starting when?');
  String get chooseLength => _t('कक्षाको समय', 'Length of the class');
  String minutes(int m) => _t('${n(m)} मिनेट', '$m minutes');
  String get chooseTopicFirst => _t('पहिले एकाइ छान्नुहोस्।', 'Choose a unit first.');
  String get noTopics =>
      _t('यो कक्षाको पाठ अझै थपिएको छैन।', 'No topics have been added for this class yet.');
  String officialTopics(int edition) => _t(
      'एकाइ र घण्टा सरकारी पाठ्यक्रम ${n(edition)} बाट लिइएका हुन्। मस्यौदा साधारण ढाँचा हो, आफ्नो कक्षाअनुसार मिलाउनुहोस्।',
      'Units and hours come from the official $edition curriculum. Drafts are simple outlines to adjust for your class.');
  String get otherClass => _t('अर्को कक्षा वा विषय', 'Another class or subject');
  String get newSocialCurriculum => _t(
      'सामाजिक अध्ययनको नयाँ पाठ्यक्रम शैक्षिक सत्र २०८४ देखि लागू हुन्छ। यो योजना अहिलेको पाठ्यक्रमअनुसार हो।',
      'A new Social Studies curriculum starts in the school year 2084. This plan follows the present one.');
  String get createDraft => _t('मस्यौदा बनाउनुहोस्', 'Create draft');
  String planKind(PlanKind k) => switch (k) {
        PlanKind.daily => _t('दैनिक', 'Daily'),
        PlanKind.weekly => _t('साप्ताहिक', 'Weekly'),
        PlanKind.annual => _t('वार्षिक', 'Annual'),
        PlanKind.practical => _t('प्रयोगात्मक', 'Practical'),
      };
  String get draft => _t('मस्यौदा', 'Draft');
  String get approved => _t('स्वीकृत', 'Approved');
  String get draftNotice => _t('यो मस्यौदा हो। पढाउनुअघि जाँचेर स्वीकृत गर्नुहोस्।',
      'This is a draft. Check it and approve it before teaching.');
  String get approvedNotice => _t('यो योजना स्वीकृत छ। सम्पादन गरे फेरि मस्यौदा हुन्छ।',
      'This plan is approved. Editing it turns it back into a draft.');
  String get planTitle => _t('शीर्षक', 'Title');
  String get outcomes => _t('सिकाइ उपलब्धि', 'Learning outcomes');
  String get materials => _t('आवश्यक सामग्री', 'Materials');
  String get safety => _t('सुरक्षा', 'Safety');
  String get lessonSteps => _t('क्रियाकलाप', 'Activities');
  String get assessment => _t('मूल्याङ्कन', 'Assessment');
  String get stepTime => _t('समय वा दिन', 'Time or day');
  String get stepTitle => _t('क्रियाकलापको नाम', 'Activity name');
  String get stepDetail => _t('के गर्ने', 'What to do');
  String get addStep => _t('क्रियाकलाप थप्नुहोस्', 'Add an activity');
  String get removeStep => _t('यो क्रियाकलाप हटाउनुहोस्', 'Remove this activity');
  String get edit => _t('सम्पादन', 'Edit');
  String get save => _t('सुरक्षित गर्नुहोस्', 'Save');
  String get approvePlan => _t('जाँचें, स्वीकृत गर्छु', 'Checked, approve');
  String get delete => _t('हटाउनुहोस्', 'Delete');
  String get deletePlanQuestion =>
      _t('यो पाठ योजना हटाउने? यसलाई फिर्ता ल्याउन सकिँदैन।',
          'Delete this lesson plan? This cannot be undone.');
  String get discardQuestion =>
      _t('सुरक्षित नगरी बाहिर जाने?', 'Leave without saving your changes?');
  String get discard => _t('बाहिर जानुहोस्', 'Leave');

  // Homework
  String get newHomework => _t('नयाँ गृहकार्य', 'New homework');
  String get noHomeworkSet => _t('अहिलेसम्म गृहकार्य दिइएको छैन।', 'No homework set yet.');
  String get homeworkTitle => _t('गृहकार्यको नाम', 'Homework title');
  String get instructions => _t('के गर्ने?', 'What should students do?');
  String get tooShort => _t('अलि प्रस्ट लेख्नुहोस्', 'Please write a little more');
  String get dueWhen => _t('कहिलेसम्म बुझाउने?', 'When is it due?');
  String get giveHomework => _t('विद्यार्थीलाई दिनुहोस्', 'Give to students');
  String dueDate(DateTime d) =>
      _t('${shortDate(d)} सम्म', 'Due ${shortDate(d)}');
  String toCheck(int c) => _t('${n(c)} जाँच्न बाँकी', '$c to check');
  String handedIn(int c, int total) =>
      _t('${n(total)} मध्ये ${n(c)} ले बुझाए', '$c of $total handed in');
  String get waitingReview => _t('जाँच्न बाँकी', 'To check');
  String get reviewedWork => _t('जाँचिसकेको', 'Checked');
  String get notHandedIn => _t('नबुझाएका विद्यार्थी', 'Not handed in');
  String get onTime => _t('समयमै', 'On time');
  String get late => _t('ढिलो', 'Late');
  String get deleteHomeworkQuestion => _t(
      'यो गृहकार्य हटाउने? यसलाई फिर्ता ल्याउन सकिँदैन।',
      'Delete this homework? This cannot be undone.');
  String get cannotDeleteHomework => _t(
      'विद्यार्थीले काम सुरु गरिसकेकाले यो गृहकार्य हटाउन मिल्दैन।',
      'Students have already started, so this homework cannot be deleted.');
  String get studentAnswer => _t('विद्यार्थीको उत्तर', "Student's answer");
  String get howWasIt => _t('काम कस्तो छ?', 'How is the work?');
  String result(ReviewResult r) => switch (r) {
        ReviewResult.understood => _t('राम्रो बुझेको', 'Understood'),
        ReviewResult.needsImprovement => _t('केही सुधार', 'Needs improvement'),
        ReviewResult.redo => _t('फेरि गर्ने', 'Do it again'),
      };
  String get feedback => _t('प्रतिक्रिया', 'Feedback');
  String get sendFeedback => _t('प्रतिक्रिया पठाउनुहोस्', 'Send feedback');
  String get chooseResult => _t('पहिले नतिजा छान्नुहोस्।', 'Choose a result first.');
  String get redoNeedsFeedback =>
      _t('के सुधार्ने भनेर लेख्नुहोस्।', 'Write what the student should change.');
  String get toDo => _t('गर्न बाँकी', 'To do');
  String get handedInWaiting => _t('शिक्षकले जाँच्दै', 'Waiting for your teacher');
  String get teacherFeedback => _t('शिक्षकको प्रतिक्रिया', "Your teacher's feedback");
  String get yourAnswer => _t('तपाईंको उत्तर', 'Your answer');
  String get saveForLater => _t('पछि गर्न राख्नुहोस्', 'Save for later');
  String get handIn => _t('बुझाउनुहोस्', 'Hand in');
  String get handInAgain => _t('फेरि बुझाउनुहोस्', 'Hand in again');
  String get canStillChange => _t(
      'बुझाइसक्नुभयो। शिक्षकले नजाँचेसम्म बदल्न मिल्छ।',
      'Handed in. You can still change it until your teacher checks it.');
  String get writeAnswerFirst =>
      _t('बुझाउनुअघि उत्तर लेख्नुहोस्।', 'Write an answer before handing it in.');
  String get noHomeworkYet => _t('अहिलेसम्म गृहकार्य छैन।', 'No homework yet.');

  // Questions
  String get questions => _t('प्रश्न', 'Questions');
  String get askTeacher => _t('शिक्षकलाई सोध्नुहोस्', 'Ask a teacher');
  String get whichTeacher => _t('कुन विषय?', 'Which subject?');
  String get yourQuestion => _t('तपाईंको प्रश्न', 'Your question');
  String get sendQuestion => _t('प्रश्न पठाउनुहोस्', 'Send question');
  String get questionPrivacy => _t(
      'तपाईंको प्रश्न शिक्षक र विद्यालय प्रशासनले मात्र देख्छन्। फोन नम्बर वा ठेगाना नलेख्नुहोस्।',
      'Only your teacher and the school office can see your question. Do not write a phone number or address.');
  String get supervised => _t('यो कुराकानी विद्यालय प्रशासनले हेर्न सक्छ।',
      'The school office can read this conversation.');
  String get noPhoneNumbers => _t('सुरक्षाका लागि फोन नम्बर पठाउन मिल्दैन।',
      'For safety, phone numbers cannot be sent.');
  String get noQuestions => _t('अहिलेसम्म प्रश्न छैन।', 'No questions yet.');
  String get waitingForYou => _t('उत्तर दिन बाँकी', 'Waiting for your answer');
  String get waitingForTeacher => _t('उत्तरको प्रतीक्षामा', 'Waiting for an answer');
  String get answered => _t('उत्तर आएको', 'Answered');
  String get reported => _t('हेर्न भनिएका', 'Reported');
  String get allConversations => _t('सबै कुराकानी', 'All conversations');
  String get writeReply => _t('सन्देश लेख्नुहोस्', 'Write a message');
  String get send => _t('पठाउनुहोस्', 'Send');
  String get report => _t('विद्यालयलाई जानकारी दिनुहोस्', 'Tell the school office');
  String get reportReason => _t('के भयो?', 'What happened?');
  String get reportSent => _t('विद्यालय प्रशासनलाई पठाइयो। अर्को व्यक्तिलाई थाहा दिइँदैन।',
      'Sent to the school office. The other person is not told.');
  String get closeReport => _t('हेरें, बन्द गर्नुहोस्', 'Checked, close report');
  String get reportedConversations =>
      _t('रिपोर्ट गरिएको कुराकानी', 'Reported conversations');

  // Administrators
  String get students => _t('विद्यार्थी', 'Students');
  String get teachers => _t('शिक्षक', 'Teachers');
  String get sections => _t('सेक्सन', 'Sections');
  String get attention => _t('आज ध्यान दिनुपर्ने', 'Needs attention today');
  String get consentMissing =>
      _t('अभिभावकको सहमति बाँकी', 'Guardian consent missing');
  String get unassigned =>
      _t('शिक्षक नतोकिएका विषय', 'Subjects without a teacher');
  String get weeklyHoliday => _t('साप्ताहिक बिदा', 'Weekly holiday');
  String get approvals => _t('विद्यालय स्वीकृति', 'School approvals');
  String waitingCount(int c) => _t(
      '${n(c)} विद्यालय जाँचको प्रतीक्षामा',
      c == 1 ? '1 school waiting for a check' : '$c schools waiting for a check');
  String get nothingWaiting =>
      _t('जाँच गर्न बाँकी विद्यालय छैन।', 'No schools are waiting.');
  String get applicant => _t('आवेदक', 'Applicant');
  String get approve => _t('स्वीकृत', 'Approve');
  String get reject => _t('अस्वीकार', 'Reject');
  String get rejectReason => _t('अस्वीकार गर्नुको कारण', 'Reason for rejecting');
  String get cancel => _t('रद्द', 'Cancel');
  String get approvedTitle => _t('विद्यालय स्वीकृत भयो', 'School approved');
  String approvedBody(String code, String id) => _t(
      'प्रशासकलाई यो विवरण दिनुहोस्।\nविद्यालय कोड: $code\nपरिचय नम्बर: $id',
      'Give the administrator these details.\nSchool code: $code\nID number: $id');

  // Dates
  static const _weekdaysNe = [
    'सोमबार', 'मंगलबार', 'बुधबार', 'बिहीबार', 'शुक्रबार', 'शनिबार', 'आइतबार' //
  ];
  static const _weekdaysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday' //
  ];
  static const _bsNe = [
    'वैशाख', 'जेठ', 'असार', 'साउन', 'भदौ', 'असोज', //
    'कात्तिक', 'मंसिर', 'पुस', 'माघ', 'फागुन', 'चैत'
  ];
  static const _bsEn = [
    'Baisakh', 'Jestha', 'Asar', 'Shrawan', 'Bhadra', 'Ashwin', //
    'Kartik', 'Mangsir', 'Poush', 'Magh', 'Falgun', 'Chaitra'
  ];
  static const _adEn = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December'
  ];

  String weekday(int isoWeekday) =>
      (ne ? _weekdaysNe : _weekdaysEn)[isoWeekday - 1];

  /// Two or three letters for the head of a calendar column.
  String weekdayShort(int isoWeekday) => ne
      ? const ['सोम', 'मंगल', 'बुध', 'बिही', 'शुक्र', 'शनि', 'आइत'][isoWeekday - 1]
      : _weekdaysEn[isoWeekday - 1].substring(0, 3);

  /// Bikram Sambat when the year is known, otherwise the Gregorian date.
  String mainDate(DateTime date) {
    final bs = BsDate.fromAd(date);
    if (bs == null) return englishDate(date);
    final month = (ne ? _bsNe : _bsEn)[bs.month - 1];
    return '${weekday(date.weekday)}, ${n(bs.day)} $month ${n(bs.year)}';
  }

  /// Without the year, for example Wednesday, 15 Poush.
  String shortDate(DateTime date) {
    final bs = BsDate.fromAd(date);
    if (bs == null) return englishDate(date);
    return '${weekday(date.weekday)}, ${n(bs.day)} ${(ne ? _bsNe : _bsEn)[bs.month - 1]}';
  }

  String planDates(LessonPlan plan) {
    if (plan.startsOn == plan.endsOn) return mainDate(plan.startsOn);
    if (plan.kind == PlanKind.annual) {
      final bs = BsDate.fromAd(plan.startsOn);
      if (bs != null) return _t('शैक्षिक वर्ष ${n(bs.year)}', 'Academic year ${bs.year}');
    }
    return '${shortDate(plan.startsOn)} - ${shortDate(plan.endsOn)}';
  }

  String englishDate(DateTime date) =>
      '${_weekdaysEn[date.weekday - 1]}, ${date.day} ${_adEn[date.month - 1]} ${date.year}';

  /// Minutes after midnight as a clock time, for example 11:45.
  String clock(int minutes) {
    final hour = (minutes ~/ 60) % 12 == 0 ? 12 : (minutes ~/ 60) % 12;
    return n('$hour:${(minutes % 60).toString().padLeft(2, '0')}');
  }
}
