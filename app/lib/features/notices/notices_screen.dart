import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/bs_date.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/brand.dart';
import '../../shared/widgets.dart';
import 'new_notice_screen.dart';

/// News from the school. The school administrator also writes and deletes here.
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  bool _busy = false;

  Future<void> _delete(SchoolNotice notice) async {
    if (_busy) return;
    final app = AppScope.read(context);
    final s = S(app.isNepali);
    final messenger = ScaffoldMessenger.of(context);
    if (!await askFirst(context, question: s.deleteNoticeQuestion, yes: s.delete)) return;
    setState(() => _busy = true);
    try {
      await app.backend.deleteNotice(notice.id);
    } on BackendException {
      messenger.showSnackBar(SnackBar(content: Text(s.noConnection)));
    }
    if (mounted) setState(() => _busy = false);
    app.dataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final writes = app.session?.role == AppRole.schoolAdmin;
    return Scaffold(
      appBar: appBar(s.notices),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (writes) ...[
                FilledButton(
                  key: const Key('write-notice'),
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const NewNoticeScreen())),
                  child: Text(s.writeNotice),
                ),
                const SizedBox(height: 16),
              ],
              AsyncView<List<SchoolNotice>>(
                key: ValueKey(app.dataVersion),
                load: app.backend.notices,
                builder: (context, list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty) Notice(s.noNotices),
                    for (final n in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoftCard(
                          child: _NoticeBody(
                            key: Key(n.id),
                            notice: n,
                            onDelete: writes && !_busy ? () => _delete(n) : null,
                            showAudience: writes,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Posted today or yesterday.
bool isNewNotice(SchoolNotice notice, DateTime now) =>
    dayOf(now).difference(notice.postedOn).inDays < 2;

class _NoticeBody extends StatelessWidget {
  const _NoticeBody({
    super.key,
    required this.notice,
    required this.onDelete,
    required this.showAudience,
  });

  final SchoolNotice notice;
  final VoidCallback? onDelete;
  final bool showAudience;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(s.shortDate(notice.postedOn),
                style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            if (isNewNotice(notice, AppScope.of(context).now))
              Tag(s.newTag, color: AppColors.marigold),
            if (showAudience) Tag(s.audience(notice.audience)),
          ],
        ),
        const SizedBox(height: 6),
        Text(notice.title,
            style: const TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        SelectableText(notice.text, style: const TextStyle(fontSize: 16, height: 1.5)),
        if (onDelete != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: Key('delete-${notice.id}'),
              onPressed: onDelete,
              child: Text(s.delete),
            ),
          ),
      ],
    );
  }
}

/// The newest notice, for a home screen. Tapping opens them all.
class LatestNotice extends StatelessWidget {
  const LatestNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return AsyncView<List<SchoolNotice>>(
      key: ValueKey(app.dataVersion),
      load: app.backend.notices,
      builder: (context, list) {
        final newest = list.firstOrNull;
        return InfoRow(
          key: const Key('open-notices'),
          title: newest?.title ?? s.noNotices,
          detail: newest == null ? null : s.shortDate(newest.postedOn),
          trailing: newest != null && isNewNotice(newest, app.now)
              ? Tag(s.newTag, color: AppColors.marigold)
              : const Icon(Icons.chevron_right, color: AppColors.muted),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const NoticesScreen())),
        );
      },
    );
  }
}
