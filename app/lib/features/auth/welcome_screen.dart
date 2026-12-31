import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/mock_backend.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import '../registration/register_school_screen.dart';
import 'sign_in_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _explore(BuildContext context) async {
    final app = AppScope.read(context);
    final role = await showModalBottomSheet<AppRole>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (_) => const _ExploreSheet(),
    );
    if (role == null) return;
    final (code, id) = MockBackend.demoLogins[role]!;
    await app.explore(code, id, MockBackend.demoPassword);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // Prototype only. The button disappears once a real backend is used.
    final sample = AppScope.of(context).backend is MockBackend;
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Hero(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SoftCard(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _feature(Icons.menu_book_outlined, s.featurePlan),
                            _feature(Icons.school_outlined, s.featureLearn),
                            _feature(Icons.bar_chart, s.featureTrack),
                            _feature(Icons.calendar_month_outlined, s.featureOrganise),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        key: const Key('login'),
                        style: FilledButton.styleFrom(shape: const StadiumBorder()),
                        onPressed: () => _open(context, const SignInScreen()),
                        icon: const Icon(Icons.person_outline),
                        label: Text(s.login),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const Key('register'),
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.ink,
                        ),
                        onPressed: () => _open(context, const RegisterSchoolScreen()),
                        icon: const Icon(Icons.account_balance_outlined,
                            color: AppColors.green),
                        label: Text(s.createSchool, textAlign: TextAlign.center),
                      ),
                      if (sample) ...[
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          key: const Key('guest'),
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            backgroundColor: AppColors.pale,
                            foregroundColor: AppColors.ink,
                          ),
                          onPressed: () => _explore(context),
                          icon: const Icon(Icons.visibility_outlined, color: AppColors.green),
                          label: Text(s.exploreGuest, textAlign: TextAlign.center),
                        ),
                      ],
                      const SizedBox(height: 22),
                      const Center(child: LanguageSwitch()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) => Expanded(
        child: Column(
          children: [
            Icon(icon, size: 32, color: AppColors.green),
            const SizedBox(height: 6),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, height: 1.3, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

/// The picture with the logo in its bright patch of sky.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 546 / 674,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/welcome.jpg', fit: BoxFit.cover, excludeFromSemantics: true),
              Positioned(
                top: box.maxHeight * .1,
                left: 24,
                right: 24,
                child: Column(
                  children: [
                    BrandLockup(size: box.maxWidth * .42),
                    const SizedBox(height: 2),
                    Text(S.of(context).connecting,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ExploreSheet extends StatelessWidget {
  const _ExploreSheet();

  static const icons = {
    AppRole.teacher: Icons.person_outline,
    AppRole.student: Icons.backpack_outlined,
    AppRole.parent: Icons.people_outline,
    AppRole.schoolAdmin: Icons.account_balance_outlined,
    AppRole.superAdmin: Icons.verified_user_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(s.exploreAs),
            for (final role in MockBackend.demoLogins.keys)
              ListTile(
                key: Key('demo-${role.name}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(icons[role], color: AppColors.green),
                title: Text(s.role(role),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pop(role),
              ),
            const SizedBox(height: 8),
            Notice(s.exploreNote),
          ],
        ),
      ),
    );
  }
}
