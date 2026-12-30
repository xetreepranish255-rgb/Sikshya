import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/mock_backend.dart';
import '../../data/models.dart';

/// Greeting, school and date. With a sample account, also the role buttons.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.tint,
              backgroundImage: AssetImage('assets/school.jpg'),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(s.hello(session.displayName(s.ne)),
                        style: const TextStyle(
                            fontSize: 20, height: 1.3, fontWeight: FontWeight.w800)),
                  ),
                  if (session.schoolId != null)
                    Text(session.displaySchool(s.ne),
                        style: const TextStyle(fontSize: 15, height: 1.35)),
                  Text(s.mainDate(app.now),
                      style: const TextStyle(
                          fontSize: 14, height: 1.35, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
        if (app.exploring) ...[
          const SizedBox(height: 14),
          _RoleRow(current: session.role),
        ],
      ],
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.current});

  final AppRole current;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget button(IconData icon, String ne, String en, AppRole? role) {
      final on = role == current;
      final color = on ? Colors.white : AppColors.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Semantics(
            button: true,
            selected: on,
            child: Material(
              color: on ? AppColors.green : Colors.white,
              elevation: on ? 0 : 1,
              shadowColor: const Color(0x55104060),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: Key('role-${role?.name ?? 'parent'}'),
                borderRadius: BorderRadius.circular(14),
                onTap: on
                    ? null
                    : () {
                        if (role == null) {
                          showSoon(context, s.parent);
                          return;
                        }
                        final (code, id) = MockBackend.demoLogins[role]!;
                        AppScope.read(context).explore(code, id, MockBackend.demoPassword);
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  child: Column(
                    children: [
                      Icon(icon, size: 26, color: color),
                      _fit(ne, 15, FontWeight.w700, color),
                      _fit('($en)', 12, FontWeight.w500, color),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(Icons.person_outline, 'शिक्षक', 'Teacher', AppRole.teacher),
        button(Icons.backpack_outlined, 'विद्यार्थी', 'Student', AppRole.student),
        button(Icons.account_balance_outlined, 'विद्यालय', 'School', AppRole.schoolAdmin),
        button(Icons.people_outline, 'अभिभावक', 'Parent', null),
      ],
    );
  }

  Widget _fit(String text, double size, FontWeight weight, Color color) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text,
            style: TextStyle(fontSize: size, height: 1.35, fontWeight: weight, color: color)),
      );
}

void showSoon(BuildContext context, String what) {
  final s = S(AppScope.read(context).isNepali);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s.comingSoon(what))));
}
