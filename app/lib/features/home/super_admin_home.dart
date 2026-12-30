import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class SuperAdminHome extends StatefulWidget {
  const SuperAdminHome({super.key});

  @override
  State<SuperAdminHome> createState() => _SuperAdminHomeState();
}

class _SuperAdminHomeState extends State<SuperAdminHome> {
  /// Changing this makes the list load again.
  int _version = 0;
  bool _busy = false;

  Backend get _backend => AppScope.read(context).backend;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on BackendException {
      if (mounted) {
        final s = S(AppScope.read(context).isNepali);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.noConnection)));
      }
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _version++;
      });
    }
  }

  Future<void> _approve(PendingRegistration r) => _run(() async {
        final school = await _backend.approveSchool(r.id);
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) {
            final s = S.of(context);
            return AlertDialog(
              title: Text(s.approvedTitle),
              content: SelectableText(
                  s.approvedBody(school.schoolCode, school.adminLoginId)),
              actions: [
                TextButton(
                  key: const Key('close-approved'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(s.done),
                ),
              ],
            );
          },
        );
      });

  Future<void> _reject(PendingRegistration r) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => ReasonDialog(
          title: S.of(context).rejectReason, yes: S.of(context).reject),
    );
    if (reason == null) return;
    await _run(() => _backend.rejectSchool(r.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        PageHero(greeting: s.role(AppRole.superAdmin), title: s.approvals),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: AsyncView<List<PendingRegistration>>(
            key: ValueKey(_version),
            load: _backend.pendingRegistrations,
            builder: (context, list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(list.isEmpty ? s.nothingWaiting : s.waitingCount(list.length)),
                for (final r in list) _card(s, r),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(S s, PendingRegistration r) => Padding(
        key: ValueKey(r.id),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoRow(
              title: s.ne ? r.nameNe : r.nameEn,
              detail: r.place,
              trailing: Tag(s.kind(r.kind)),
            ),
            InfoRow(title: s.iemis, detail: s.n(r.iemisCode)),
            InfoRow(title: s.applicant, detail: '${r.headName}, ${s.n(r.phone)}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: Key('reject-${r.iemisCode}'),
                    onPressed: _busy ? null : () => _reject(r),
                    child: Text(s.reject),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: Key('approve-${r.iemisCode}'),
                    onPressed: _busy ? null : () => _approve(r),
                    child: Text(s.approve),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
