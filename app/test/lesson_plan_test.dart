import 'package:flutter_test/flutter_test.dart';
import 'package:shiksha_setu/core/bs_date.dart';
import 'package:shiksha_setu/data/backend.dart';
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

  PlanRequest request(PlanKind kind, {int classIndex = 2, int minutes = 45, bool nepali = false}) =>
      PlanRequest(
        taughtClass: classes[classIndex],
        topicId: 'g9-force',
        kind: kind,
        startsOn: today,
        minutes: minutes,
        nepali: nepali,
      );

  Future<int> missing() async =>
      (await backend.teacherDashboard()).periods.where((p) => !p.hasPlan).length;

  test('every taught class has topics for its own grade only', () async {
    for (final c in classes) {
      final topics = await backend.topics(c);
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
    expect(plan.steps.map((s) => s.label),
        ['Wednesday', 'Thursday', 'Friday', 'Monday', 'Tuesday']);
    expect(plan.endsOn, DateTime.utc(2027, 1, 5));
  });

  test('an annual plan covers BS 2083 but not today\'s lesson', () async {
    final plan = await backend.draftPlan(request(PlanKind.annual));
    expect(plan.startsOn, DateTime.utc(2026, 4, 14));
    expect(plan.endsOn, DateTime.utc(2027, 4, 13));
    await backend.approvePlan(plan.id);
    expect(await missing(), 1);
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
