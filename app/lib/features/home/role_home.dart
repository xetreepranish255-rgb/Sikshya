import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../homework/student_homework_tab.dart';
import '../homework/teacher_homework_tab.dart';
import '../lesson_plans/plans_tab.dart';
import 'school_admin_home.dart';
import 'student_home.dart';
import 'super_admin_home.dart';
import 'teacher_home.dart';

/// Chooses screens by role. This is for convenience only: what a person may
/// read or change is decided by the database, never by the app.
class RoleHome extends StatefulWidget {
  const RoleHome({super.key, required this.session});

  final Session session;

  @override
  State<RoleHome> createState() => _RoleHomeState();
}

class _RoleHomeState extends State<RoleHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final session = widget.session;
    // Questions join this bar next.
    final teacher = session.role == AppRole.teacher;
    final student = session.role == AppRole.student;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          switch (session.role) {
            AppRole.teacher => TeacherHome(
                session: session,
                openHomework: () => setState(() => _index = 2),
              ),
            AppRole.student => StudentHome(session: session),
            AppRole.schoolAdmin => SchoolAdminHome(session: session),
            AppRole.superAdmin => const SuperAdminHome(),
          },
          if (teacher) const PlansTab(),
          if (teacher) const TeacherHomeworkTab(),
          if (student) const StudentHomeworkTab(),
          _ProfileTab(session: session),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.sky,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: s.home),
          if (teacher)
            NavigationDestination(icon: const Icon(Icons.menu_book_outlined), label: s.plans),
          if (teacher || student)
            NavigationDestination(
                icon: const Icon(Icons.assignment_outlined), label: s.homework),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: s.profile),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(
          greeting: s.profile,
          title: session.displayName(s.ne),
          subtitle: s.role(session.role),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(s.language),
              const LanguageSwitch(),
              if (session.schoolId != null) ...[
                SectionTitle(s.school),
                Text(session.displaySchool(s.ne), style: const TextStyle(fontSize: 17)),
              ],
              const SizedBox(height: 28),
              OutlinedButton(
                key: const Key('sign-out'),
                onPressed: () => AppScope.read(context).signOut(),
                child: Text(s.signOut),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
