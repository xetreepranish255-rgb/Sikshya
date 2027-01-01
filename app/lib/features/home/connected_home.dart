import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';
import '../fun/fun_rows.dart';
import '../notices/new_notice_screen.dart';
import '../notices/notices_screen.dart';
import '../textbooks/textbooks_screen.dart';
import 'home_header.dart';

/// Home of a real account while the app is being connected to the database. It
/// shows only what is really saved. Each role gets its full home back when all
/// of that home is connected.
class ConnectedHome extends StatelessWidget {
  const ConnectedHome({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        HomeHeader(session: session),
        const SizedBox(height: 16),
        Notice(s.connectedSoFar),
        SectionTitle(s.notices),
        const LatestNotice(),
        if (session.role == AppRole.schoolAdmin) ...[
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('home-write-notice'),
            onPressed: () => open(const NewNoticeScreen()),
            child: Text(s.writeNotice),
          ),
        ],
        const FunRows(),
        SectionTitle(s.textbooks),
        InfoRow(
          key: const Key('textbooks'),
          title: s.textbooks,
          detail: s.textbooksDetail,
          trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
          onTap: () => open(const TextbooksScreen()),
        ),
      ],
    );
  }
}
