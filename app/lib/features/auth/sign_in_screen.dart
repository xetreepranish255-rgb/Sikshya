import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/mock_backend.dart';
import '../../shared/widgets.dart';
import '../registration/register_school_screen.dart';
import 'bridge_picture.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _id = TextEditingController();
  final _password = TextEditingController();
  BackendError? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _id.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    BackendError? error;
    try {
      await AppScope.read(context)
          .signIn(toAsciiDigits(_code.text), toAsciiDigits(_id.text), _password.text);
    } on BackendException catch (e) {
      error = e.error;
    }
    // A successful sign-in replaces this screen.
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String? needed(String v) => v.isEmpty ? s.needed : null;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: AppColors.sky,
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Align(
                          alignment: Alignment.centerRight, child: LanguageSwitch()),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: const Text('शिक्षा सेतु',
                                style: TextStyle(
                                    fontSize: 44, height: 1.3, fontWeight: FontWeight.w800)),
                          ),
                          Text(s.tagline, style: const TextStyle(fontSize: 17)),
                        ],
                      ),
                    ),
                    const BridgePicture(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppField(
                        key: const Key('school-code'),
                        label: s.schoolCode,
                        controller: _code,
                        validator: needed),
                    AppField(
                        key: const Key('login-id'),
                        label: s.loginId,
                        controller: _id,
                        validator: needed),
                    AppField(
                        key: const Key('password'),
                        label: s.password,
                        controller: _password,
                        obscure: true,
                        action: TextInputAction.done,
                        onSubmitted: _submit,
                        validator: needed),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: ErrorText(_error == BackendError.wrongDetails
                            ? s.wrongDetails
                            : s.noConnection),
                      ),
                    FilledButton(
                      key: const Key('sign-in'),
                      onPressed: _busy ? null : _submit,
                      child: Text(s.signIn),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('register'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const RegisterSchoolScreen()),
                      ),
                      child: Text(s.registerSchool, textAlign: TextAlign.center),
                    ),
                    _DemoAccounts(
                      onPick: (code, id) {
                        _code.text = code;
                        _id.text = id;
                        _password.text = MockBackend.demoPassword;
                        _submit();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Prototype only. It disappears by itself once a real backend is used.
class _DemoAccounts extends StatelessWidget {
  const _DemoAccounts({required this.onPick});

  final void Function(String code, String id) onPick;

  @override
  Widget build(BuildContext context) {
    if (AppScope.of(context).backend is! MockBackend) return const SizedBox.shrink();
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(s.demoAccounts),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: role, value: (code, id))
                in MockBackend.demoLogins.entries)
              ActionChip(
                key: Key('demo-${role.name}'),
                label: Text(s.role(role)),
                onPressed: () => onPick(code, id),
              ),
          ],
        ),
      ],
    );
  }
}
