import '../core/bs_date.dart';
import 'backend.dart';
import 'models.dart';

/// Conversations for the prototype, with the same rules as the database.
class QuestionStore {
  QuestionStore({required this.today, required List<TaughtClass> science}) {
    final day = today();
    SubjectTeacher sarita(String sectionId) => SubjectTeacher(
          teacherId: 'teacher-14',
          name: 'Sarita Adhikari',
          nameNe: 'सरिता अधिकारी',
          taughtClass: science.firstWhere((c) => c.sectionId == sectionId),
        );
    const ramesh = SubjectTeacher(
      teacherId: 'teacher-07',
      name: 'Ramesh Khanal',
      nameNe: 'रमेश खनाल',
      taughtClass: TaughtClass(
          sectionId: 's-9a',
          grade: 9,
          section: 'A',
          subject: 'Mathematics',
          subjectNe: 'गणित'),
    );
    _teachers['student-0904'] = [sarita('s-9a'), ramesh];

    void add(String id, String studentId, String name, String nameNe,
        SubjectTeacher teacher, List<(bool, String, int)> messages) {
      _questions.add(Question(
        id: id,
        studentId: studentId,
        studentName: name,
        studentNameNe: nameNe,
        teacher: teacher,
        messages: [
          for (final (fromStudent, text, daysAgo) in messages)
            QuestionMessage(
                fromStudent: fromStudent,
                text: text,
                sentOn: day.subtract(Duration(days: daysAgo))),
        ],
      ));
    }

    add('mass', 'student-0904', 'Aarav Rai', 'आरव राई', sarita('s-9a'), [
      (true, 'तौल र पिण्ड एउटै हो?', 4),
      (
        false,
        'होइन। पिण्ड वस्तुमा भएको पदार्थको मात्रा हो। तौल त्यसमा लाग्ने गुरुत्व बल हो।',
        3
      ),
    ]);
    add('triangle', 'student-0904', 'Aarav Rai', 'आरव राई', ramesh,
        [(true, 'त्रिभुजका तीनै कोणको जोड सधैं १८० डिग्री किन हुन्छ?', 1)]);
    add('bus', 'student-0901', 'Anisha Limbu', 'अनिशा लिम्बू', sarita('s-9a'),
        [(true, 'म्याम, बस अचानक रोकिँदा हामी किन अगाडि झुक्छौं?', 1)]);
    add('work', 'student-0951', 'Vivek Thapa', 'विवेक थापा', sarita('s-9b'),
        [(true, 'झोला बोकेर उभिँदा कार्य शून्य हुन्छ र?', 0)]);
    add('water', 'student-0802', 'Sunita Chaudhary', 'सुनिता चौधरी', sarita('s-8a'),
        [(true, 'ध्वनि पानीमा हावाभन्दा छिटो किन जान्छ?', 0)]);
  }

  final DateTime Function() today;
  final Map<String, List<SubjectTeacher>> _teachers = {};
  final List<Question> _questions = [];
  final Map<String, String> _reports = {};

  bool _canSee(Question q, Session who) => switch (who.role) {
        AppRole.student => q.studentId == who.userId,
        AppRole.teacher => q.teacher.teacherId == who.userId,
        // All sample conversations belong to the sample school.
        AppRole.schoolAdmin => who.schoolId == 'school-1',
        AppRole.superAdmin || AppRole.parent => false,
      };

  Question _with(Question q, {List<QuestionMessage>? messages, String? report}) =>
      Question(
        id: q.id,
        studentId: q.studentId,
        studentName: q.studentName,
        studentNameNe: q.studentNameNe,
        teacher: q.teacher,
        messages: messages ?? q.messages,
        reportReason: report,
      );

  /// Newest first. Only the school administrator is shown reports.
  List<Question> visibleTo(Session who) => [
        for (final q in _questions.reversed)
          if (_canSee(q, who))
            _with(q,
                report: who.role == AppRole.schoolAdmin ? _reports[q.id] : null),
      ];

  Question open(String id, Session who) => visibleTo(who).firstWhere(
        (q) => q.id == id,
        orElse: () => throw const BackendException(BackendError.notFound),
      );

  List<SubjectTeacher> teachersOf(String studentId) => _teachers[studentId] ?? const [];

  String _checked(String text, int shortest) {
    if (hasMobileNumber(text)) throw const BackendException(BackendError.phoneNumber);
    final trimmed = text.trim();
    if (trimmed.length < shortest) {
      throw const BackendException(BackendError.notAllowed);
    }
    return trimmed;
  }

  void ask(Session student, SubjectTeacher teacher, String text, {required String id}) {
    final mine = teachersOf(student.userId).any((t) =>
        t.teacherId == teacher.teacherId &&
        t.taughtClass.sectionId == teacher.taughtClass.sectionId &&
        t.taughtClass.subject == teacher.taughtClass.subject);
    if (!mine) throw const BackendException(BackendError.notAllowed);
    _questions.add(Question(
      id: id,
      studentId: student.userId,
      studentName: student.name,
      studentNameNe: student.nameNe,
      teacher: teacher,
      messages: [
        QuestionMessage(fromStudent: true, text: _checked(text, 5), sentOn: today()),
      ],
    ));
  }

  Question _asParticipant(String id, Session who) {
    if (who.role != AppRole.student && who.role != AppRole.teacher) {
      throw const BackendException(BackendError.notAllowed);
    }
    return open(id, who);
  }

  void reply(String id, Session who, String text) {
    final q = _asParticipant(id, who);
    final message = QuestionMessage(
        fromStudent: who.role == AppRole.student,
        text: _checked(text, 1),
        sentOn: today());
    _questions[_questions.indexWhere((x) => x.id == id)] =
        _with(q, messages: [...q.messages, message]);
  }

  void report(String id, Session who, String reason) {
    _asParticipant(id, who);
    if (reason.trim().length < 3) {
      throw const BackendException(BackendError.notAllowed);
    }
    final earlier = _reports[id];
    _reports[id] = earlier == null ? reason.trim() : '$earlier\n${reason.trim()}';
  }

  void closeReport(String id, Session who) {
    open(id, who);
    _reports.remove(id);
  }
}
