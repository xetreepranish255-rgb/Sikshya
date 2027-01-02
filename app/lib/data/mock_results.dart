import 'backend.dart';
import 'curriculum.dart';
import 'mock_homework.dart';
import 'models.dart';

/// Tests and marks for the prototype, with the same rules as the database:
/// a teacher reaches only their own tests, and families only published marks.
class ResultStore {
  ResultStore({required DateTime today, required List<TaughtClass> science}) {
    TaughtClass inClass9(String subject, String subjectNe) => TaughtClass(
        sectionId: 's-9a', grade: 9, section: 'A', subject: subject, subjectNe: subjectNe);
    TaughtClass inClass8(String subject, String subjectNe) => TaughtClass(
        sectionId: 's-8a', grade: 8, section: 'A', subject: subject, subjectNe: subjectNe);
    TaughtClass scienceIn(String section) => science.firstWhere((c) => c.sectionId == section);
    void add(String teacher, TaughtClass c, String title, int full, int daysAgo,
        List<double?> marks, {bool published = true}) {
      final students = studentsIn(c.sectionId);
      _tests.add(ClassTest(
        id: 'test-${_tests.length + 1}',
        teacherId: teacher,
        taughtClass: c,
        exam: title.isEmpty ? ExamKind.firstTerminal : ExamKind.classTest,
        title: title,
        fullMarks: full,
        heldOn: today.subtract(Duration(days: daysAgo)),
        published: published,
        marks: {for (final (i, m) in marks.indexed) students[i].id: m},
      ));
    }

    // Without a name of its own it is the first terminal exam.
    const terminal = '';
    add('teacher-14', scienceIn('s-9a'), terminal, 50, 40, [38, 44, 29, 41, 33.5]);
    add('teacher-07', inClass9('Mathematics', 'गणित'), terminal, 50, 39, [31, 46, 22, 35, 40]);
    add('teacher-09', inClass9('English', 'अंग्रेजी'), terminal, 50, 38, [42, 39, 27, 36, null]);
    add('teacher-11', inClass9('Nepali', 'नेपाली'), terminal, 50, 37, [40, 43, 35, 38, 32]);
    add('teacher-14', scienceIn('s-8a'), terminal, 50, 40, [36, 28, 45]);
    add('teacher-14', scienceIn('s-8a'), 'एकाइ परीक्षा / Unit test', 20, 9, [15, null, 18.5]);
    // Not finished, so no family may see it.
    add('teacher-14', scienceIn('s-9a'), 'एकाइ ७ परीक्षा / Unit 7 test', 20, 2, [16, 18],
        published: false);
    const social = 'Social Studies';
    const socialNe = 'सामाजिक अध्ययन';
    add('teacher-05', inClass9(social, socialNe), terminal, 50, 36, [35, 41, 30, 37, 39]);
    add('teacher-07', inClass8('Mathematics', 'गणित'), terminal, 50, 39, [30, 15, 47]);
    add('teacher-09', inClass8('English', 'अंग्रेजी'), terminal, 50, 38, [41, 25, 44]);
    add('teacher-11', inClass8('Nepali', 'नेपाली'), terminal, 50, 37, [37, 31, 42]);
    add('teacher-05', inClass8(social, socialNe), terminal, 50, 36, [33, 28, 46]);
    add('teacher-05', inClass8(healthSubject.$2, healthSubject.$1), terminal, 50, 35, [41, 34, 43]);
  }

  /// Which children each parent account may see. A real school sets this after
  /// checking who the guardian is.
  static const _children = {
    'parent-0904': ['student-0904', 'student-0815'],
  };

  final List<ClassTest> _tests = [];
  int _nextId = 1;

  static List<Person> studentsIn(String sectionId) => [
        for (final s in mockStudents)
          if (s.sectionId == sectionId) Person(id: s.id, name: s.name, nameNe: s.nameNe),
      ];

  // ---------- Teacher ----------

  List<ClassTest> forTeacher(String teacherId) =>
      _tests.where((t) => t.teacherId == teacherId).toList()
        ..sort((a, b) => b.heldOn.compareTo(a.heldOn));

  int _own(String id, String teacherId) {
    final index = _tests.indexWhere((t) => t.id == id && t.teacherId == teacherId);
    if (index < 0) throw const BackendException(BackendError.notFound);
    return index;
  }

  void save(ClassTest test) {
    final students = studentsIn(test.taughtClass.sectionId).map((s) => s.id).toSet();
    final valid = (test.exam != ExamKind.classTest || test.title.isNotEmpty) &&
        test.fullMarks > 0 &&
        test.fullMarks <= ClassTest.highestFullMarks &&
        students.containsAll(test.marks.keys) &&
        test.marks.values.every((m) => m == null || (m >= 0 && m <= test.fullMarks)) &&
        (!test.published ||
            test.taughtClass.optional && test.marks.isNotEmpty ||
            test.marks.length == students.length);
    if (!valid) throw const BackendException(BackendError.notAllowed);
    final again = _tests.any((t) =>
        t.id != test.id &&
        t.exam == test.exam &&
        t.exam != ExamKind.classTest &&
        t.taughtClass.sectionId == test.taughtClass.sectionId &&
        t.taughtClass.subject == test.taughtClass.subject);
    if (again) throw const BackendException(BackendError.duplicateExam);
    if (test.id.isEmpty) {
      _tests.add(test.withId('new-test-${_nextId++}'));
    } else {
      _tests[_own(test.id, test.teacherId)] = test;
    }
  }

  void delete(String id, String teacherId) => _tests.removeAt(_own(id, teacherId));

  bool hasTests(int grade, String subject) =>
      _tests.any((t) => t.taughtClass.grade == grade && t.taughtClass.subject == subject);

  // ---------- Students and parents ----------

  List<Learner> childrenOf(String parentId) => [
        for (final id in _children[parentId] ?? const <String>[])
          for (final s in mockStudents)
            if (s.id == id) _child(s),
      ];

  static List<Learner> everyStudent() => [for (final s in mockStudents) _child(s)];

  /// 's-9a' is grade 9, section A.
  static (int, String) classOf(String sectionId) {
    final name = sectionId.substring(2);
    final split = name.length - 1;
    return (int.parse(name.substring(0, split)), name.substring(split).toUpperCase());
  }

  static Learner _child(MockStudent s) {
    final (grade, section) = classOf(s.sectionId);
    return Learner(
      id: s.id,
      name: s.name,
      nameNe: s.nameNe,
      grade: grade,
      section: section,
    );
  }

  List<TestResult> resultsOf(String studentId) => [
        for (final t in _tests)
          if (t.published && t.marks.containsKey(studentId))
            TestResult(
              exam: t.exam,
              title: t.title,
              subject: t.taughtClass.subject,
              subjectNe: t.taughtClass.subjectNe,
              classGrade: t.taughtClass.grade,
              section: t.taughtClass.section,
              heldOn: t.heldOn,
              fullMarks: t.fullMarks,
              marks: t.marks[studentId],
            ),
      ]..sort((a, b) => b.heldOn.compareTo(a.heldOn));
}
