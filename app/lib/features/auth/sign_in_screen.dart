import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';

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
    if (!mounted) return;
    if (error == null) {
      // The home screen is now underneath.
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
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
      appBar: appBar(s.signIn),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: BrandLockup(size: 120)),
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
