import 'grading.dart';

enum AppRole { superAdmin, schoolAdmin, teacher, student, parent }

enum SchoolKind { community, private }

class Session {
  const Session({
    required this.userId,
    required this.name,
    required this.nameNe,
    required this.role,
    this.schoolId,
    this.schoolName = '',
    this.schoolNameNe = '',
    this.weeklyHolidays = const {DateTime.saturday},
  });

  final String userId;
  final String name;
  final String nameNe;
  final AppRole role;

  /// Null only for a super administrator.
  final String? schoolId;
  final String schoolName;
  final String schoolNameNe;

  /// Set by each school: Saturday only, or Saturday and Sunday.
  final Set<int> weeklyHolidays;

  String displayName(bool ne) => ne ? nameNe : name;
  String displaySchool(bool ne) => ne ? schoolNameNe : schoolName;
}

class RegistrationDraft {
  const RegistrationDraft({
    required this.kind,
    required this.nameEn,
    required this.nameNe,
    required this.iemisCode,
    required this.province,
    required this.district,
    required this.municipality,
    required this.ward,
    required this.headName,
    required this.phone,
    required this.password,
  });

  final SchoolKind kind;
  final String nameEn;
  final String nameNe;
  final String iemisCode;
  final String province;
  final String district;
  final String municipality;
  final int ward;
  final String headName;
  final String phone;
  final String password;
}

/// What a super administrator sees. It has no password.
class PendingRegistration {
  const PendingRegistration({
    required this.id,
    required this.kind,
    required this.nameEn,
    required this.nameNe,
    required this.iemisCode,
    required this.place,
    required this.headName,
    required this.phone,
  });

  final String id;
  final SchoolKind kind;
  final String nameEn;
  final String nameNe;
  final String iemisCode;
  final String place;
  final String headName;
  final String phone;
}

class ApprovedSchool {
  const ApprovedSchool({required this.schoolCode, required this.adminLoginId});

  final String schoolCode;
  final String adminLoginId;
}

enum PeriodState { finished, now, upcoming }

class ClassPeriod {
  const ClassPeriod({
    required this.startMinute,
    required this.endMinute,
    required this.subject,
    required this.subjectNe,
    required this.grade,
    required this.section,
    required this.room,
    this.sectionId = '',
    this.planId,
  });

  final int startMinute;
  final int endMinute;
  final String subject;
  final String subjectNe;
  final int grade;
  final String section;
  final String room;
  final String sectionId;

  /// The approved plan that covers this class today, if there is one.
  final String? planId;

  bool get hasPlan => planId != null;

  PeriodState stateAt(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (minute >= endMinute) return PeriodState.finished;
    return minute >= startMinute ? PeriodState.now : PeriodState.upcoming;
  }
}

class TeacherDashboard {
  const TeacherDashboard({
    required this.periods,
    required this.toReview,
    required this.openQuestions,
    required this.diaryFilled,
    required this.attendanceLeft,
  });

  final List<ClassPeriod> periods;
  final int toReview;
  final int openQuestions;
  final bool diaryFilled;

  /// Classes without attendance today.
  final int attendanceLeft;
}

class LearningResource {
  const LearningResource({
    required this.title,
    required this.titleNe,
    required this.subject,
    required this.subjectNe,
    required this.sizeMb,
  });

  final String title;
  final String titleNe;
  final String subject;
  final String subjectNe;
  final int sizeMb;
}

/// A link to an official textbook file. The file itself is not part of the app.
class Textbook {
  const Textbook({
    required this.grade,
    required this.subject,
    required this.inNepali,
    required this.pages,
    required this.url,
  });

  final int grade;
  final String subject;
  final bool inNepali;
  final int pages;
  final String url;
}

class StudentDashboard {
  const StudentDashboard({
    required this.periods,
    required this.homework,
    required this.resources,
  });

  final List<ClassPeriod> periods;
  /// Work that still has to be handed in, soonest first.
  final List<StudentHomework> homework;
  final List<LearningResource> resources;
}

class SchoolDashboard {
  const SchoolDashboard({
    required this.students,
    required this.teachers,
    required this.sections,
    required this.consentMissing,
    required this.unassignedSubjects,
    this.reports = 0,
  });

  final int students;
  final int teachers;
  final int sections;
  final int consentMissing;
  final int unassignedSubjects;

  /// Conversations someone asked the school to look at.
  final int reports;
}

enum NoticeAudience { everyone, teachers, students }

/// News from the school office, in the words the school wrote.
class SchoolNotice {
  const SchoolNotice({
    required this.id,
    required this.schoolId,
    required this.audience,
    required this.title,
    required this.text,
    required this.postedOn,
  });

  static const longestTitle = 120;
  static const longestText = 3000;

  final String id;
  final String schoolId;
  final NoticeAudience audience;
  final String title;
  final String text;
  final DateTime postedOn;
}

/// A student or teacher in a list.
class Person {
  const Person({required this.id, required this.name, required this.nameNe});

  final String id;
  final String name;
  final String nameNe;
}

/// A student with their class, for their parent or the school office.
class Learner {
  const Learner({
    required this.id,
    required this.name,
    required this.nameNe,
    required this.grade,
    required this.section,
  });

  final String id;
  final String name;
  final String nameNe;
  final int grade;
  final String section;
}

/// A subject one class of the school has.
class SchoolSubject {
  const SchoolSubject({
    required this.id,
    required this.grade,
    required this.name,
    required this.nameNe,
    required this.creditHours,
    required this.optional,
  });

  static const longestName = 60;
  static const mostCreditHours = 10;

  final String id;
  final int grade;
  final String name;
  final String nameNe;

  /// How much it counts in the GPA.
  final int creditHours;

  /// Only some students take it, so a missing mark does not hold back the GPA.
  final bool optional;
}

enum Presence { present, absent, leave }

/// Attendance can be entered or corrected this many days back.
const attendanceDays = 7;

/// The Letter Grading Directive asks for this much before a final exam.
const examAttendancePercent = 75;

class AttendanceRecord {
  const AttendanceRecord(this.days);

  /// School days with attendance taken, newest first.
  final List<(DateTime, Presence)> days;

  int count(Presence presence) => days.where((d) => d.$2 == presence).length;

  /// One digit after the point, cut and not rounded up. Null before the first day.
  double? get percent =>
      days.isEmpty ? null : (count(Presence.present) * 1000 ~/ days.length) / 10;
}

/// One class on one day, for the school office.
class SectionAttendance {
  const SectionAttendance({
    required this.grade,
    required this.section,
    required this.students,
    required this.present,
  });

  final int grade;
  final String section;
  final int students;

  /// Null when attendance has not been taken.
  final int? present;
}

/// The school exams share a marksheet. A class test stands alone.
enum ExamKind { classTest, firstTerminal, secondTerminal, thirdTerminal, annual }

/// One test taken by one class in one subject. For its teacher only.
class ClassTest {
  const ClassTest({
    required this.id,
    required this.teacherId,
    required this.taughtClass,
    required this.exam,
    required this.title,
    required this.fullMarks,
    required this.heldOn,
    required this.published,
    required this.marks,
  });

  static const longestTitle = 120;
  static const highestFullMarks = 100;

  final String id;
  final String teacherId;
  final TaughtClass taughtClass;
  final ExamKind exam;

  /// Written by the teacher for a class test. Empty for a school exam.
  final String title;
  final int fullMarks;
  final DateTime heldOn;

  /// Students and parents see marks only after the teacher publishes them.
  final bool published;

  /// By student id. Null means absent; a missing student has no mark yet.
  final Map<String, double?> marks;

  ClassTest withId(String id) => ClassTest(
        id: id,
        teacherId: teacherId,
        taughtClass: taughtClass,
        exam: exam,
        title: title,
        fullMarks: fullMarks,
        heldOn: heldOn,
        published: published,
        marks: marks,
      );
}

/// A mark without a needless ".0".
String markText(double mark) =>
    mark == mark.roundToDouble() ? '${mark.toInt()}' : '$mark';

/// One published test result of one student.
class TestResult {
  const TestResult({
    required this.exam,
    required this.title,
    required this.subject,
    required this.subjectNe,
    required this.classGrade,
    required this.section,
    required this.heldOn,
    required this.fullMarks,
    required this.marks,
  });

  final ExamKind exam;
  final String title;
  final String subject;
  final String subjectNe;

  /// The class the student was in, such as 9.
  final int classGrade;
  final String section;
  final DateTime heldOn;
  final int fullMarks;

  /// Null when the student was absent.
  final double? marks;

  /// Null when the student was absent.
  Grade? get grade => marks == null ? null : Grade.of(marks!, fullMarks);
}

enum PlanKind { daily, weekly, annual, practical }

/// One subject taught to one section by the signed-in teacher.
class TaughtClass {
  const TaughtClass({
    required this.sectionId,
    required this.grade,
    required this.section,
    required this.subject,
    required this.subjectNe,
    this.optional = false,
  });

  final String sectionId;
  final int grade;
  final String section;
  final String subject;
  final String subjectNe;

  /// Not every student of the class takes it.
  final bool optional;

  /// A teacher can have two subjects in one class.
  String get id => '$sectionId-$subject';
}

/// One unit of a subject. Title and hours come from the published curriculum.
class CurriculumTopic {
  const CurriculumTopic({
    required this.id,
    required this.number,
    required this.title,
    required this.titleNe,
    required this.hours,
    required this.parts,
  });

  final String id;
  final int number;
  final String title;
  final String titleNe;
  final int hours;

  /// What the unit covers, as (Nepali, English). Never empty.
  final List<(String, String)> parts;
}

/// Notes that come with the app, as (Nepali, English).
class ReadyNotes {
  const ReadyNotes({required this.points, required this.questions});

  final List<(String, String)> points;
  final List<({(String, String) question, (String, String) answer})> questions;
}

/// How to explain one topic of a unit in class, as (Nepali, English).
class TopicNote {
  const TopicNote({required this.explain, this.activity});

  final (String, String) explain;

  /// An example, sum or activity.
  final (String, String)? activity;
}

/// A question in the style of the final exams, in our own words, with a marked answer.
class ExamQuestion {
  const ExamQuestion({
    required this.marks,
    required this.papers,
    required this.question,
    required this.answer,
  });

  final int marks;

  /// Past papers we have read that asked about the same topic. Often empty.
  final List<String> papers;
  final (String, String) question;
  final (String, String) answer;
}

/// One question a teacher can put in a paper.
class BankQuestion {
  const BankQuestion({
    required this.unit,
    required this.marks,
    required this.question,
    required this.answer,
  });

  /// Number of the unit in the book.
  final int unit;
  final int marks;
  final (String, String) question;
  final (String, String) answer;
}

/// Something a teacher wrote for themselves about a unit.
class OwnNote {
  const OwnNote({
    required this.id,
    required this.teacherId,
    required this.unitId,
    required this.question,
    required this.text,
  });

  final String id;
  final String teacherId;
  final String unitId;

  /// Empty for a plain note. Otherwise [text] is the answer.
  final String question;
  final String text;
}

class UnitNotes {
  const UnitNotes({
    required this.ready,
    required this.own,
    this.exam = const [],
    this.topics = const [],
  });

  /// Null for a unit nobody has written notes for yet.
  final ReadyNotes? ready;
  final List<OwnNote> own;
  final List<ExamQuestion> exam;

  /// One for each of [CurriculumTopic.parts], in the same order.
  final List<TopicNote> topics;
}

class PlanRequest {
  const PlanRequest({
    required this.taughtClass,
    required this.topicId,
    required this.kind,
    required this.startsOn,
    required this.minutes,
    required this.nepali,
    this.part = 0,
  });

  final TaughtClass taughtClass;

  /// Not used for an annual plan, which covers every topic.
  final String? topicId;

  /// Which of the topic's parts to teach, or to start the week with.
  final int part;
  final PlanKind kind;
  final DateTime startsOn;
  final int minutes;
  final bool nepali;
}

class PlanStep {
  const PlanStep({required this.label, required this.title, required this.detail});

  /// Minutes, a weekday or teaching hours, depending on the kind of plan.
  final String label;
  final String title;
  final String detail;
}

class LessonPlan {
  const LessonPlan({
    required this.id,
    required this.kind,
    required this.taughtClass,
    required this.title,
    required this.startsOn,
    required this.endsOn,
    required this.outcomes,
    required this.materials,
    required this.safety,
    required this.steps,
    required this.assessment,
    this.approved = false,
  });

  final String id;
  final PlanKind kind;
  final TaughtClass taughtClass;
  final String title;
  final DateTime startsOn;
  final DateTime endsOn;
  final String outcomes;
  final String materials;
  final String safety;
  final List<PlanStep> steps;
  final String assessment;
  final bool approved;

  bool covers(DateTime day) => !day.isBefore(startsOn) && !day.isAfter(endsOn);

  LessonPlan copyWith({
    String? title,
    String? outcomes,
    String? materials,
    String? safety,
    List<PlanStep>? steps,
    String? assessment,
    bool? approved,
  }) =>
      LessonPlan(
        id: id,
        kind: kind,
        taughtClass: taughtClass,
        startsOn: startsOn,
        endsOn: endsOn,
        title: title ?? this.title,
        outcomes: outcomes ?? this.outcomes,
        materials: materials ?? this.materials,
        safety: safety ?? this.safety,
        steps: steps ?? this.steps,
        assessment: assessment ?? this.assessment,
        approved: approved ?? this.approved,
      );
}

enum ReviewResult { understood, needsImprovement, redo }

class Homework {
  const Homework({
    required this.id,
    required this.teacherId,
    required this.taughtClass,
    required this.title,
    required this.instructions,
    required this.dueOn,
  });

  final String id;
  final String teacherId;
  final TaughtClass taughtClass;
  final String title;
  final String instructions;
  final DateTime dueOn;
}

class Submission {
  const Submission({
    required this.id,
    required this.homeworkId,
    required this.studentId,
    required this.studentName,
    required this.studentNameNe,
    required this.answer,
    this.submittedOn,
    this.result,
    this.feedback = '',
    this.waiting = false,
  });

  final String id;
  final String homeworkId;
  final String studentId;
  final String studentName;
  final String studentNameNe;
  final String answer;

  /// Null while the student is still writing.
  final DateTime? submittedOn;

  /// The latest review. It stays visible while a student does the work again.
  final ReviewResult? result;
  final String feedback;

  /// Handed in and not reviewed since.
  final bool waiting;

  bool get submitted => submittedOn != null;

  /// Reviewed for good. Only "redo" lets the student write again.
  bool get finished => !waiting && result != null && result != ReviewResult.redo;

  bool isLate(Homework homework) => submittedOn?.isAfter(homework.dueOn) ?? false;
}

class StudentHomework {
  const StudentHomework({required this.homework, this.submission});

  final Homework homework;
  final Submission? submission;

  bool get toDo {
    final s = submission;
    return s == null || (!s.waiting && !s.finished);
  }
}

/// One homework as its teacher sees it.
class HomeworkProgress {
  const HomeworkProgress({
    required this.homework,
    required this.submissions,
    required this.missing,
  });

  final Homework homework;

  /// Handed-in work only. Unfinished answers stay private to the student.
  final List<Submission> submissions;

  /// (English, Nepali) names of students who have not handed in yet.
  final List<(String, String)> missing;

  int get waiting => submissions.where((s) => s.waiting).length;
  int get total => submissions.length + missing.length;
}

/// A teacher the signed-in student may ask, with the class and subject.
class SubjectTeacher {
  const SubjectTeacher({
    required this.teacherId,
    required this.name,
    required this.nameNe,
    required this.taughtClass,
  });

  final String teacherId;
  final String name;
  final String nameNe;
  final TaughtClass taughtClass;
}

class QuestionMessage {
  const QuestionMessage({
    required this.fromStudent,
    required this.text,
    required this.sentOn,
  });

  final bool fromStudent;
  final String text;
  final DateTime sentOn;
}

class Question {
  const Question({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentNameNe,
    required this.teacher,
    required this.messages,
    this.reportReason,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentNameNe;
  final SubjectTeacher teacher;
  final List<QuestionMessage> messages;

  /// An open report. Filled in only for the school administrator.
  final String? reportReason;

  /// The teacher wrote last. A new message from the student opens it again.
  bool get answered => !messages.last.fromStudent;
}
