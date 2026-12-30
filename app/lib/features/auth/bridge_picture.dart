import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// A suspension bridge between two hills. "Setu" means bridge.
class BridgePicture extends StatelessWidget {
  const BridgePicture({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 390 / 170,
        child: CustomPaint(painter: _BridgePainter()),
      ),
    );
  }
}

class _BridgePainter extends CustomPainter {
  const _BridgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390, size.height / 170);

    Path shape(List<Offset> points) => Path()..addPolygon(points, true);
    canvas.drawPath(
      shape(const [
        Offset(0, 84), Offset(70, 20), Offset(130, 76), Offset(200, 0), //
        Offset(268, 72), Offset(330, 30), Offset(390, 80),
        Offset(390, 170), Offset(0, 170),
      ]),
      Paint()..color = const Color(0xFFE4F2FB),
    );
    final hill = Paint()..color = AppColors.forest;
    canvas.drawPath(
        shape(const [Offset(0, 130), Offset(44, 130), Offset(64, 170), Offset(0, 170)]), hill);
    canvas.drawPath(
        shape(const [Offset(390, 130), Offset(346, 130), Offset(326, 170), Offset(390, 170)]), hill);

    Paint line(double width) => Paint()
      ..color = AppColors.navy
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;

    double cable(double x) {
      final t = (x - 195) / 165;
      return 20 + 80 * (1 - t * t);
    }

    for (var x = 60.0; x < 360; x += 30) {
      canvas.drawLine(Offset(x, cable(x)), Offset(x, 130), line(1.5));
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, 40)
        ..lineTo(30, 20)
        ..quadraticBezierTo(195, 180, 360, 20)
        ..lineTo(390, 40),
      line(4),
    );
    canvas.drawLine(const Offset(0, 132), const Offset(390, 132), line(7));
    canvas.drawLine(const Offset(30, 14), const Offset(30, 170), line(10));
    canvas.drawLine(const Offset(360, 14), const Offset(360, 170), line(10));

    void child(double x, Color bag) {
      canvas.drawCircle(Offset(x, 99), 6, Paint()..color = const Color(0xFF7A4A2B));
      canvas.drawRect(Rect.fromLTWH(x - 6, 106, 12, 13), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(x - 12, 107, 6, 11), Paint()..color = bag);
      canvas.drawRect(Rect.fromLTWH(x - 5, 119, 10, 10), Paint()..color = AppColors.navy);
    }

    child(136, AppColors.marigold);
    child(166, AppColors.error);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BridgePainter oldDelegate) => false;
}
