import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'gk_screen.dart';
import 'riddles_screen.dart';

/// The way in to riddles and general knowledge, for every home screen.
class FunRows extends StatelessWidget {
  const FunRows({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget row(String id, IconData icon, String title, String detail, Widget screen) => InfoRow(
          key: Key(id),
          title: title,
          detail: detail,
          trailing: Icon(icon, color: AppColors.green, size: 28),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => screen)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(s.funLearning),
        row('open-riddles', Icons.psychology_alt_outlined, s.riddles, s.riddlesDetail,
            const RiddlesScreen()),
        row('open-gk', Icons.public, s.generalKnowledge, s.gkDetail, const GkScreen()),
      ],
    );
  }
}
