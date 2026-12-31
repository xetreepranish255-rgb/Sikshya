import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/core/bs_date.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/curriculum.dart';
import 'package:shiksha_setu/data/official_units.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';

void main() {
  final today = DateTime.utc(2026, 12, 30); // Wednesday
  late MockBackend backend;
  late List<TaughtClass> classes;

  Future<void> signIn(AppRole role) {
    final (code, id) = MockBackend.demoLogins[role]!;
    return backend.signIn(
        schoolCode: code, loginId: id, password: MockBackend.demoPassword);
  }

  setUp(() async {
    backend = MockBackend(
        latency: Duration.zero, clock: () => today.add(const Duration(hours: 5)));
    await signIn(AppRole.teacher);
    classes = await backend.taughtClasses();
  });

  PlanRequest request(PlanKind kind, {
    int classIndex = 2,
    int minutes = 45,
    bool nepali = false,
    String topicId = 'g9-science-7',
    int part = 3,
  }) =>
      PlanRequest(
        taughtClass: classes[classIndex],
        topicId: topicId,
        part: part,
        kind: kind,
        startsOn: today,
        minutes: minutes,
        nepali: nepali,
      );

  Future<int> missing() async =>
      (await backend.teacherDashboard()).periods.where((p) => !p.hasPlan).length;

  test('every taught class has topics for its own grade only', () async {
    for (final c in classes) {
      final topics = await backend.topics(c.grade, c.subject);
      expect(topics, isNotEmpty);
      expect(topics.every((t) => t.id.startsWith('g${c.grade}-')), isTrue);
    }
  });

  test('a draft does not count as ready until it is approved', () async {
    expect(await missing(), 1);
    final plan = await backend.draftPlan(request(PlanKind.daily));
    expect(plan.approved, isFalse);
    expect(await missing(), 1);
    await backend.approvePlan(plan.id);
    expect(await missing(), 0);
  });

  test('editing an approved plan turns it back into a draft', () async {
    final plan = await backend.draftPlan(request(PlanKind.daily));
    final approved = await backend.approvePlan(plan.id);
    final saved = await backend.savePlan(approved.copyWith(title: 'Mine'));
    expect(saved.title, 'Mine');
    expect(saved.approved, isFalse);
    expect(await missing(), 1);
  });

  test('daily activities fill the class time exactly', () async {
    for (final minutes in [35, 45, 60, 90]) {
      final plan = await backend.draftPlan(request(PlanKind.daily, minutes: minutes));
      final total = plan.steps
          .map((s) => int.parse(s.label.split(' ').first))
          .reduce((a, b) => a + b);
      expect(total, minutes);
      expect(plan.steps.every((s) => !s.label.startsWith('0')), isTrue);
    }
  });

  test('a weekly plan skips the school\'s weekly holidays', () async {
    final plan = await backend.draftPlan(request(PlanKind.weekly));
    // Newton's second and third laws, elasticity, then a check.
    expect(plan.steps.map((s) => s.label), ['Wednesday', 'Thursday', 'Friday', 'Monday']);
    expect(plan.steps.first.title, "Newton's second law");
    expect(plan.endsOn, DateTime.utc(2027, 1, 4));
  });

  test('an annual plan covers BS 2083 but not today\'s lesson', () async {
    final plan = await backend.draftPlan(request(PlanKind.annual));
    expect(plan.startsOn, DateTime.utc(2026, 4, 14));
    expect(plan.endsOn, DateTime.utc(2027, 4, 13));
    await backend.approvePlan(plan.id);
    expect(await missing(), 1);
  });

  test('official hours add up to the printed totals', () {
    const expected = {
      'Nepali': (160, 162), 'English': (160, 160), 'Mathematics': (160, 160), //
      'Science': (160, 160), 'Social Studies': (128, 128),
    };
    expect(officialUnits.length, 15);
    officialUnits.forEach((key, units) {
      final (nine, ten) = key.$1 == 8 ? (160, 160) : expected[key.$2]!;
      expect(units.fold(0, (sum, u) => sum + u.hours), key.$1 == 9 ? nine : ten, reason: '$key');
      expect(units.map((u) => u.number), [for (var i = 1; i <= units.length; i++) i]);
      expect(units.every((u) => u.parts.isNotEmpty), isTrue);
      final weeks = suggestedWeeks(units);
      expect(weeks.first.first, 1);
      expect(weeks.last.last, teachingWeeks);
      expect(weeks.last.lastMonth, 11); // Falgun, before the final exams
    });
  });

  test('an annual plan lists every official unit with its hours', () async {
    final plan = await backend.draftPlan(request(PlanKind.annual));
    expect(plan.steps.length, 19);
    expect(plan.steps[6].label, '11 hours');
    expect(plan.steps[6].title, '7. Force and motion');
    expect(plan.steps[6].detail, startsWith('Suggested: weeks 10–12, Shrawan'));
    expect(plan.outcomes, contains('160'));
  });

  test('every part of every unit makes a daily, weekly and practical draft', () async {
    for (final c in [classes[0], classes[1], classes[3]]) {
      for (final u in curriculumFor(c.grade, c.subject)) {
        for (var i = 0; i < u.parts.length; i++) {
          for (final kind in [PlanKind.daily, PlanKind.weekly, PlanKind.practical]) {
            final plan = await backend.draftPlan(
                request(kind, classIndex: classes.indexOf(c), topicId: u.id, part: i));
            expect(plan.steps, isNotEmpty);
            expect(plan.safety, isNotEmpty);
          }
        }
      }
    }
  });

  test('a practical always includes safety', () async {
    final plan = await backend.draftPlan(request(PlanKind.practical, nepali: true));
    expect(plan.safety, isNotEmpty);
    expect(plan.materials, isNotEmpty);
    expect(plan.steps.first.title, contains('सुरक्षा'));
  });

  test('students cannot open or create lesson plans', () async {
    final id = (await backend.lessonPlans()).first.id;
    await signIn(AppRole.student);
    final notAllowed = throwsA(isA<BackendException>()
        .having((e) => e.error, 'error', BackendError.notAllowed));
    expect(backend.lessonPlans(), notAllowed);
    expect(backend.lessonPlan(id), notAllowed);
    expect(backend.draftPlan(request(PlanKind.daily)), notAllowed);
    expect(backend.approvePlan(id), notAllowed);
  });

  test('teaching days skip holidays and never loop forever', () {
    final friday = DateTime.utc(2027, 1, 1);
    expect(teachingDays(friday, {DateTime.saturday, DateTime.sunday}, 2),
        [friday, DateTime.utc(2027, 1, 4)]);
    expect(teachingDays(friday, {1, 2, 3, 4, 5, 6, 7}, 2), isEmpty);
  });
}
