import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

enum _Step { school, head, sent }

class RegisterSchoolScreen extends StatefulWidget {
  const RegisterSchoolScreen({super.key});

  @override
  State<RegisterSchoolScreen> createState() => _RegisterSchoolScreenState();
}

class _RegisterSchoolScreenState extends State<RegisterSchoolScreen> {
  final _form = GlobalKey<FormState>();
  final _nameNe = TextEditingController();
  final _nameEn = TextEditingController();
  final _iemis = TextEditingController();
  final _province = TextEditingController();
  final _district = TextEditingController();
  final _municipality = TextEditingController();
  final _ward = TextEditingController();
  final _headName = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  SchoolKind _kind = SchoolKind.community;
  _Step _step = _Step.school;
  bool _busy = false;
  BackendError? _error;

  @override
  void dispose() {
    for (final c in [
      _nameNe, _nameEn, _iemis, _province, _district, //
      _municipality, _ward, _headName, _phone, _password,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _digits(TextEditingController c) => toAsciiDigits(c.text.trim());

  void _next() {
    if (_form.currentState!.validate()) setState(() => _step = _Step.head);
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    BackendError? error;
    try {
      await AppScope.read(context).guest.registerSchool(RegistrationDraft(
            kind: _kind,
            nameEn: _nameEn.text.trim(),
            nameNe: _nameNe.text.trim(),
            iemisCode: _digits(_iemis),
            province: _province.text.trim(),
            district: _district.text.trim(),
            municipality: _municipality.text.trim(),
            ward: int.parse(_digits(_ward)),
            headName: _headName.text.trim(),
            phone: _digits(_phone),
            password: _password.text,
          ));
    } on BackendException catch (e) {
      error = e.error;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error == null) _step = _Step.sent;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PopScope(
      canPop: _step != _Step.head,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = _Step.school);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.tint,
          surfaceTintColor: Colors.transparent,
          title: Text(s.registration,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            // A new key per step starts the next step at the top.
            key: ValueKey(_step),
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: switch (_step) {
                  _Step.school => _schoolStep(s),
                  _Step.head => _headStep(s),
                  _Step.sent => _sentStep(s),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Semantics(
          header: true,
          child: Text(text,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        ),
      );

  List<Widget> _schoolStep(S s) {
    String? needed(String v) => v.isEmpty ? s.needed : null;
    return [
      // Registration still goes to the sample data.
      Notice(s.registrationSample),
      const SizedBox(height: 16),
      _heading(s.schoolDetails),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final kind in SchoolKind.values)
            ChoiceChip(
              label: Text(s.kind(kind)),
              selected: _kind == kind,
              onSelected: (_) => setState(() => _kind = kind),
            ),
        ],
      ),
      const SizedBox(height: 18),
      AppField(
          key: const Key('name-ne'), label: s.nameNe, controller: _nameNe, validator: needed),
      AppField(
          key: const Key('name-en'), label: s.nameEn, controller: _nameEn, validator: needed),
      AppField(
        key: const Key('iemis'),
        label: s.iemis,
        controller: _iemis,
        keyboardType: TextInputType.number,
        validator: (v) =>
            RegExp(r'^\d{6,12}$').hasMatch(toAsciiDigits(v)) ? null : s.badIemis,
      ),
      AppField(
          key: const Key('province'),
          label: s.province,
          controller: _province,
          validator: needed),
      AppField(
          key: const Key('district'),
          label: s.district,
          controller: _district,
          validator: needed),
      AppField(
          key: const Key('municipality'),
          label: s.municipality,
          controller: _municipality,
          validator: needed),
      AppField(
        key: const Key('ward'),
        label: s.ward,
        controller: _ward,
        keyboardType: TextInputType.number,
        action: TextInputAction.done,
        validator: (v) {
          final ward = int.tryParse(toAsciiDigits(v)) ?? 0;
          return ward >= 1 && ward <= 40 ? null : s.badWard;
        },
      ),
      FilledButton(key: const Key('next'), onPressed: _next, child: Text(s.next)),
    ];
  }

  List<Widget> _headStep(S s) => [
        _heading(s.headDetails),
        AppField(
          key: const Key('head-name'),
          label: s.headName,
          controller: _headName,
          autofillHints: const [AutofillHints.name],
          validator: (v) => v.length < 2 ? s.needed : null,
        ),
        AppField(
          key: const Key('phone'),
          label: s.phone,
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: (v) =>
              RegExp(r'^\d{7,10}$').hasMatch(toAsciiDigits(v)) ? null : s.badPhone,
        ),
        AppField(
          key: const Key('new-password'),
          label: s.newPassword,
          controller: _password,
          obscure: true,
          action: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          validator: (v) => v.length < 8 ? s.badPassword : null,
        ),
        Notice(s.approvalNotice),
        const SizedBox(height: 16),
        if (_error != null) ...[
          ErrorText(_error == BackendError.duplicateSchool
              ? s.duplicateSchool
              : s.noConnection),
          const SizedBox(height: 16),
        ],
        FilledButton(
          key: const Key('submit-registration'),
          onPressed: _busy ? null : _submit,
          child: Text(s.submitRegistration, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => setState(() => _step = _Step.school),
          child: Text(s.back),
        ),
      ];

  List<Widget> _sentStep(S s) => [
        _heading(s.sentTitle),
        Notice(s.sentBody, color: AppColors.mint),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.done),
        ),
      ];
}
