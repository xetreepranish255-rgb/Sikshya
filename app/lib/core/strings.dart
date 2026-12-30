import 'package:flutter/widgets.dart';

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
  String get tagline => _t('विद्यालय, शिक्षक र विद्यार्थी जोड्ने पुल',
      'A bridge between school, teacher and student');
  String get schoolCode => _t('विद्यालय कोड', 'School code');
  String get loginId => _t('परिचय नम्बर', 'ID number');
  String get password => _t('पासवर्ड वा पिन', 'Password or PIN');
  String get signIn => _t('साइन इन गर्नुहोस्', 'Sign in');
  String get registerSchool =>
      _t('नयाँ विद्यालय दर्ता गर्नुहोस्', 'Register a new school');
  String get demoAccounts => _t('नमुना खाता', 'Demo accounts');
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
      _t('कक्षा ${n(grade)} $section', 'Grade $grade $section');
  String role(AppRole r) => switch (r) {
        AppRole.superAdmin => _t('सुपर प्रशासक', 'Super administrator'),
        AppRole.schoolAdmin => _t('विद्यालय प्रशासक', 'School administrator'),
        AppRole.teacher => _t('शिक्षक', 'Teacher'),
        AppRole.student => _t('विद्यार्थी', 'Student'),
      };

  // Teacher and student
  String get todaysClasses => _t('आजका कक्षा', "Today's classes");
  String get now => _t('अहिले', 'Now');
  String get finished => _t('सकियो', 'Finished');
  String get planReady => _t('पाठ योजना तयार छ', 'Lesson plan ready');
  String get planMissing => _t('पाठ योजना तयार छैन', 'No lesson plan yet');
  String get waiting => _t('तपाईंलाई पर्खिरहेका', 'Waiting for you');
  String get homeworkToReview => _t('गृहकार्य जाँच', 'Homework to review');
  String get studentQuestions => _t('विद्यार्थीका प्रश्न', 'Student questions');
  String get diary => _t('आजको शिक्षण डायरी', "Today's teaching diary");
  String get notFilled => _t('बाँकी', 'Not filled');
  String get filled => _t('भरियो', 'Filled');
  String get homework => _t('गृहकार्य', 'Homework');
  String get noHomework => _t('अहिले बुझाउन बाँकी गृहकार्य छैन।',
      'You have no homework to hand in right now.');
  String dueIn(int days) => switch (days) {
        <= 0 => _t('आज बुझाउने', 'Due today'),
        1 => _t('भोलि बुझाउने', 'Due tomorrow'),
        _ => _t('${n(days)} दिनमा बुझाउने', 'Due in $days days'),
      };
  String room(String r) => _t('कोठा ${n(r)}', 'Room $r');
  String get resources => _t('पढ्ने सामग्री', 'Learning materials');
  String sizeMb(int mb) => '${n(mb)} MB';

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

  /// Bikram Sambat when the year is known, otherwise the Gregorian date.
  String mainDate(DateTime date) {
    final bs = BsDate.fromAd(date);
    if (bs == null) return englishDate(date);
    final month = (ne ? _bsNe : _bsEn)[bs.month - 1];
    return '${weekday(date.weekday)}, ${n(bs.day)} $month ${n(bs.year)}';
  }

  String englishDate(DateTime date) =>
      '${_weekdaysEn[date.weekday - 1]}, ${date.day} ${_adEn[date.month - 1]} ${date.year}';

  /// Minutes after midnight as a clock time, for example 11:45.
  String clock(int minutes) {
    final hour = (minutes ~/ 60) % 12 == 0 ? 12 : (minutes ~/ 60) % 12;
    return n('$hour:${(minutes % 60).toString().padLeft(2, '0')}');
  }
}
