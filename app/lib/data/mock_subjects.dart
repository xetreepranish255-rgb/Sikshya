import 'backend.dart';
import 'curriculum.dart';
import 'models.dart';

/// Subjects of each school for the prototype. A school starts with the five
/// official ones and adds its own.
class SubjectStore {
  final _schools = <String, List<SchoolSubject>>{};

  /// Classes given to a teacher together with a new subject.
  final _given = <(String, TaughtClass)>[];
  int _nextId = 1;

  /// Invented teachers of the sample school. The first is the demo account.
  static const teachers = [
    Person(id: 'teacher-14', name: 'Sarita Adhikari', nameNe: 'सरिता अधिकारी'),
    Person(id: 'teacher-07', name: 'Ramesh Khatiwada', nameNe: 'रमेश खतिवडा'),
    Person(id: 'teacher-09', name: 'Anju Shrestha', nameNe: 'अञ्जु श्रेष्ठ'),
    Person(id: 'teacher-11', name: 'Dilip Ghimire', nameNe: 'दिलीप घिमिरे'),
    Person(id: 'teacher-05', name: 'Kabita Limbu', nameNe: 'कविता लिम्बू'),
  ];

  List<SchoolSubject> _of(String schoolId) => _schools[schoolId] ??= [
        for (final grade in curriculumGrades)
          for (final (ne, en) in curriculumSubjects)
            SchoolSubject(
              id: 'core-$grade-$en',
              grade: grade,
              name: en,
              nameNe: ne,
              creditHours: officialCreditHours(grade, en),
              optional: false,
            ),
      ];

  List<SchoolSubject> list(String schoolId, int grade) =>
      _of(schoolId).where((s) => s.grade == grade).toList();

  void add(String schoolId, SchoolSubject subject, String? teacherId, List<TaughtClass> sections) {
    final all = _of(schoolId);
    final valid = subject.name.isNotEmpty &&
        subject.nameNe.isNotEmpty &&
        subject.name.length <= SchoolSubject.longestName &&
        subject.nameNe.length <= SchoolSubject.longestName &&
        subject.creditHours >= 1 &&
        subject.creditHours <= SchoolSubject.mostCreditHours &&
        (teacherId == null || teachers.any((t) => t.id == teacherId));
    if (!valid) throw const BackendException(BackendError.notAllowed);
    final again = all.any((s) =>
        s.grade == subject.grade &&
        (s.name.toLowerCase() == subject.name.toLowerCase() || s.nameNe == subject.nameNe));
    if (again) throw const BackendException(BackendError.duplicateSubject);
    all.add(SchoolSubject(
      id: 'subject-${_nextId++}',
      grade: subject.grade,
      name: subject.name,
      nameNe: subject.nameNe,
      creditHours: subject.creditHours,
      optional: subject.optional,
    ));
    if (teacherId != null) _given.addAll([for (final c in sections) (teacherId, c)]);
  }

  SchoolSubject find(String schoolId, String id) => _of(schoolId).firstWhere(
        (s) => s.id == id,
        orElse: () => throw const BackendException(BackendError.notFound),
      );

  void remove(String schoolId, SchoolSubject subject) {
    _of(schoolId).remove(subject);
    _given.removeWhere((g) => g.$2.grade == subject.grade && g.$2.subject == subject.name);
  }

  List<TaughtClass> givenTo(String teacherId) => [
        for (final (id, c) in _given)
          if (id == teacherId) c,
      ];
}
