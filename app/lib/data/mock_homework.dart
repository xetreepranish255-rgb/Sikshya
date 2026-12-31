import 'backend.dart';
import 'models.dart';

class MockStudent {
  const MockStudent(this.id, this.name, this.nameNe, this.sectionId);

  final String id;
  final String name;
  final String nameNe;
  final String sectionId;
}

/// Invented students. The first one is the demo student account.
const mockStudents = [
  MockStudent('student-0904', 'Aarav Rai', 'आरव राई', 's-9a'),
  MockStudent('student-0901', 'Anisha Limbu', 'अनिशा लिम्बू', 's-9a'),
  MockStudent('student-0912', 'Bikash Rajbanshi', 'विकास राजवंशी', 's-9a'),
  MockStudent('student-0915', 'Puja Karki', 'पूजा कार्की', 's-9a'),
  MockStudent('student-0921', 'Sabin Tamang', 'सविन तामाङ', 's-9a'),
  MockStudent('student-0951', 'Vivek Thapa', 'विवेक थापा', 's-9b'),
  MockStudent('student-0957', 'Rojina Shrestha', 'रोजिना श्रेष्ठ', 's-9b'),
  MockStudent('student-1003', 'Manisha Poudel', 'मनिषा पौडेल', 's-10b'),
  MockStudent('student-1010', 'Suresh Meche', 'सुरेश मेचे', 's-10b'),
  MockStudent('student-0802', 'Sunita Chaudhary', 'सुनिता चौधरी', 's-8a'),
  MockStudent('student-0809', 'Kiran Gurung', 'किरण गुरुङ', 's-8a'),
  MockStudent('student-0815', 'Asmita Rai', 'अस्मिता राई', 's-8a'),
];

/// Holds homework and answers for the prototype, with the same rules as the
/// database: teachers reach only their own homework, students only their own
/// answers, and checked work is locked.
class HomeworkStore {
  HomeworkStore({required this.today, required List<TaughtClass> science}) {
    final day = today();
    Homework homework(String id, String teacherId, TaughtClass c, String title,
            String instructions, int dueInDays) =>
        Homework(
          id: id,
          teacherId: teacherId,
          taughtClass: c,
          title: title,
          instructions: instructions,
          dueOn: day.add(Duration(days: dueInDays)),
        );
    final class9a = science.firstWhere((c) => c.sectionId == 's-9a');
    final class10b = science.firstWhere((c) => c.sectionId == 's-10b');
    _homework.addAll([
      homework(
          'inertia',
          'teacher-14',
          class9a,
          'जडत्वका तीन उदाहरण',
          'घर, बाटो वा खेलमैदानमा देखेका जडत्वका तीन उदाहरण लेख्नुहोस्। '
              'हरेकमा किन त्यस्तो हुन्छ, एक वाक्यमा बताउनुहोस्।',
          1),
      homework(
          'first-law',
          'teacher-14',
          class9a,
          'न्युटनको पहिलो नियम',
          'न्युटनको पहिलो नियम आफ्नै शब्दमा लेख्नुहोस्।',
          -2),
      homework(
          'pressure',
          'teacher-14',
          class10b,
          'चापका दुई हिसाब',
          '१. 200 N बल 4 m² मा लाग्दा चाप कति हुन्छ?\n'
              '२. चक्कुको धार तिखो हुँदा काट्न किन सजिलो हुन्छ?',
          1),
      homework(
          'maths',
          'teacher-07',
          const TaughtClass(
              sectionId: 's-9a',
              grade: 9,
              section: 'A',
              subject: 'Mathematics',
              subjectNe: 'गणित'),
          'अभ्यास ५.२',
          'प्रश्न १ देखि ६ सम्म हल गर्नुहोस् र उत्तर लेख्नुहोस्।',
          3),
    ]);
    void answered(String homeworkId, String studentId, String answer, int daysAgo,
        {ReviewResult? result, String feedback = ''}) {
      _submissions.add(_submission(homeworkId, _student(studentId), answer,
          submittedOn: day.subtract(Duration(days: daysAgo)),
          result: result,
          feedback: feedback,
          waiting: result == null));
    }

    answered('inertia', 'student-0901',
        'बस रोकिँदा हामी अगाडि झुक्छौं, किनभने शरीर चालमै रहन खोज्छ।', 0);
    answered('inertia', 'student-0912',
        'कपडा टकटक्याउँदा धुलो झर्छ। रुख हल्लाउँदा फल झर्छ।', 0);
    answered(
        'first-law',
        'student-0904',
        'बल नलागेसम्म स्थिर वस्तु स्थिर रहन्छ र चलिरहेको वस्तु चलिरहन्छ।',
        3,
        result: ReviewResult.understood,
        feedback: 'राम्रो! अब "असन्तुलित बल" भन्ने शब्द पनि प्रयोग गर्नुहोस्।');
    answered('pressure', 'student-1003',
        '१. चाप = 200 ÷ 4 = 50 Pa\n२. क्षेत्रफल सानो हुँदा चाप धेरै हुन्छ।', 0);
  }

  final DateTime Function() today;
  final List<Homework> _homework = [];
  final List<Submission> _submissions = [];

  static MockStudent _student(String id) => mockStudents.firstWhere((s) => s.id == id);

  static Submission _submission(String homeworkId, MockStudent student, String answer,
          {DateTime? submittedOn,
          ReviewResult? result,
          String feedback = '',
          bool waiting = false}) =>
      Submission(
        id: '$homeworkId/${student.id}',
        homeworkId: homeworkId,
        studentId: student.id,
        studentName: student.name,
        studentNameNe: student.nameNe,
        answer: answer,
        submittedOn: submittedOn,
        result: result,
        feedback: feedback,
        waiting: waiting,
      );

  Homework _own(String id, String teacherId) => _homework.firstWhere(
        (h) => h.id == id && h.teacherId == teacherId,
        orElse: () => throw const BackendException(BackendError.notFound),
      );

  Submission? _answerOf(String homeworkId, String studentId) {
    for (final s in _submissions) {
      if (s.homeworkId == homeworkId && s.studentId == studentId) return s;
    }
    return null;
  }

  // ---------- Teacher ----------

  List<HomeworkProgress> forTeacher(String teacherId) => [
        for (final h in _homework.reversed)
          if (h.teacherId == teacherId) progress(h.id, teacherId),
      ];

  HomeworkProgress progress(String id, String teacherId) {
    final homework = _own(id, teacherId);
    final submitted =
        _submissions.where((s) => s.homeworkId == id && s.submitted).toList();
    final done = {for (final s in submitted) s.studentId};
    return HomeworkProgress(
      homework: homework,
      submissions: submitted,
      missing: [
        for (final s in mockStudents)
          if (s.sectionId == homework.taughtClass.sectionId && !done.contains(s.id))
            (s.name, s.nameNe),
      ],
    );
  }

  Homework add(Homework homework) {
    _homework.add(homework);
    return homework;
  }

  void delete(String id, String teacherId) {
    final homework = _own(id, teacherId);
    if (_submissions.any((s) => s.homeworkId == id)) {
      throw const BackendException(BackendError.hasSubmissions);
    }
    _homework.remove(homework);
  }

  void review(String id, String teacherId, ReviewResult result, String feedback) {
    final index = _submissions.indexWhere((s) => s.id == id && s.submitted);
    if (index < 0) throw const BackendException(BackendError.notFound);
    final s = _submissions[index];
    _own(s.homeworkId, teacherId);
    if (result == ReviewResult.redo && feedback.trim().isEmpty) {
      throw const BackendException(BackendError.notAllowed);
    }
    _submissions[index] = _submission(
        s.homeworkId, _student(s.studentId), s.answer,
        submittedOn: s.submittedOn, result: result, feedback: feedback.trim());
  }

  // ---------- Student ----------

  List<StudentHomework> forStudent(String studentId) {
    final section = _student(studentId).sectionId;
    return [
      for (final h in _homework)
        if (h.taughtClass.sectionId == section)
          StudentHomework(homework: h, submission: _answerOf(h.id, studentId)),
    ]..sort((a, b) => a.homework.dueOn.compareTo(b.homework.dueOn));
  }

  void answer(String homeworkId, Session who, String text, {required bool submit}) {
    final student = _student(who.userId);
    final allowed = _homework.any((h) =>
        h.id == homeworkId && h.taughtClass.sectionId == student.sectionId);
    final old = _answerOf(homeworkId, who.userId);
    final empty = submit && text.trim().isEmpty;
    // Work already handed in can be changed, but not quietly taken back.
    final takingBack = !submit && (old?.waiting ?? false);
    if (!allowed || empty || takingBack || (old?.finished ?? false)) {
      throw const BackendException(BackendError.notAllowed);
    }
    if (old != null) _submissions.remove(old);
    _submissions.add(_submission(homeworkId, student, text.trim(),
        submittedOn: submit ? today() : old?.submittedOn,
        result: old?.result,
        feedback: old?.feedback ?? '',
        waiting: submit));
  }
}
