import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/supabase_backend.dart';
import '../../shared/widgets.dart';
import '../homework/student_homework_tab.dart';
import '../questions/questions_tab.dart';
import 'calendar_tab.dart';
import 'classes_tab.dart';
import 'connected_home.dart';
import 'parent_home.dart';
import 'reports_tab.dart';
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

typedef _Destination = ({String id, IconData icon, String label, Widget page});

class _RoleHomeState extends State<RoleHome> {
  int _index = 0;

  List<_Destination> _destinations(S s) {
    final session = widget.session;
    final messages = (
      id: 'messages',
      icon: Icons.forum_outlined,
      label: s.messages,
      page: QuestionsTab(role: session.role),
    );
    final calendar = (
      id: 'calendar',
      icon: Icons.calendar_month_outlined,
      label: s.calendar,
      page: CalendarTab(weeklyHolidays: session.weeklyHolidays),
    );
    _Destination home(Widget page) =>
        (id: 'home', icon: Icons.home_outlined, label: s.home, page: page);
    if (AppScope.read(context).backend is SupabaseBackend) {
      return [home(ConnectedHome(session: session)), calendar];
    }
    return switch (session.role) {
      // In the order of TeacherTab.
      AppRole.teacher => [
          home(TeacherHome(session: session, openTab: (tab) => _open(tab.index))),
          (
            id: 'classes',
            icon: Icons.menu_book_outlined,
            label: s.classes,
            page: ClassesTab(session: session),
          ),
          messages,
          calendar,
          (id: 'reports', icon: Icons.bar_chart, label: s.reports, page: const ReportsTab()),
        ],
      AppRole.student => [
          home(StudentHome(session: session)),
          (
            id: 'homework',
            icon: Icons.assignment_outlined,
            label: s.homework,
            page: const StudentHomeworkTab(),
          ),
          messages,
          calendar,
        ],
      AppRole.schoolAdmin => [
          home(SchoolAdminHome(session: session, openQuestions: () => _open(1))),
          messages,
          calendar,
        ],
      AppRole.parent => [home(ParentHome(session: session)), calendar],
      AppRole.superAdmin => [home(const SuperAdminHome()), calendar],
    };
  }

  void _open(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final session = widget.session;
    final destinations = _destinations(s);
    final messages = destinations.indexWhere((d) => d.id == 'messages');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            key: const Key('menu'),
            tooltip: s.menu,
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu, color: AppColors.green),
          ),
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/logo.png', height: 42, excludeFromSemantics: true),
              const SizedBox(width: 8),
              const Column(
                children: [
                  Text('Shiksha Setu',
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  Text('शिक्षा सेतु',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (messages > 0)
            IconButton(
              key: const Key('bell'),
              tooltip: s.messages,
              onPressed: () => _open(messages),
              icon: _Bell(role: session.role),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Builder(
              builder: (context) => InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Scaffold.of(context).openDrawer(),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.tint,
                  child: Text(session.displayName(s.ne).characters.first,
                      semanticsLabel: s.profile,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.green)),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(backgroundColor: Colors.white, child: _Profile(session: session)),
      body: IndexedStack(
        index: _index,
        children: [for (final d in destinations) d.page],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: _open,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              key: Key('nav-${d.id}'),
              icon: Icon(d.icon),
              selectedIcon: Icon(d.icon, color: AppColors.green),
              label: d.label,
            ),
        ],
      ),
    );
  }
}

/// Shows a dot while questions wait for the teacher.
class _Bell extends StatelessWidget {
  const _Bell({required this.role});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    const bell = Icon(Icons.notifications_none, color: AppColors.green, size: 28);
    if (role != AppRole.teacher) return bell;
    final app = AppScope.of(context);
    return FutureBuilder<TeacherDashboard>(
      key: ValueKey(app.dataVersion),
      future: app.backend.teacherDashboard(),
      builder: (context, snapshot) => Badge(
        smallSize: 10,
        isLabelVisible: (snapshot.data?.openQuestions ?? 0) > 0,
        child: bell,
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.session});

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
