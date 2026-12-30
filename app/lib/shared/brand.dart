import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Logo with the name in both scripts underneath.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.size = 170});

  /// Width of the logo.
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        label: 'Shiksha Setu, शिक्षा सेतु',
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo.png', width: size),
            Text('Shiksha Setu',
                style: TextStyle(
                    fontSize: size * .2,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
            Text('शिक्षा सेतु',
                style: TextStyle(
                    fontSize: size * .19,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green)),
          ],
        ),
      );
}

/// White rounded card with a soft shadow.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x14104060), blurRadius: 14, offset: Offset(0, 4)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
      );
}
