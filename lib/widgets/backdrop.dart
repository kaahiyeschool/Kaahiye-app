import 'package:flutter/material.dart';

import '../core/theme.dart';

enum BackdropStyle { welcome, roles }

/// Qaabka midabada ee ku xeeran shaashadaha (green/blue waves).
/// Waa in lagu isticmaalo gudaha Stack.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.style});

  final BackdropStyle style;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(painter: _BackdropPainter(style)),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.style);

  final BackdropStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (style == BackdropStyle.welcome) {
      // Top-left: green wave + light stripe
      final stripe = Path()
        ..moveTo(w * 0.62, 0)
        ..lineTo(w * 0.80, 0)
        ..quadraticBezierTo(w * 0.38, h * 0.05, 0, h * 0.27)
        ..lineTo(0, h * 0.2)
        ..quadraticBezierTo(w * 0.28, h * 0.03, w * 0.62, 0)
        ..close();
      canvas.drawPath(stripe, Paint()..color = AppColors.lightGreen);

      final top = Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.62, 0)
        ..quadraticBezierTo(w * 0.28, h * 0.03, 0, h * 0.2)
        ..close();
      canvas.drawPath(top, Paint()..color = AppColors.green);

      // Bottom: green stripe + blue base
      final bottomGreen = Path()
        ..moveTo(0, h * 0.87)
        ..quadraticBezierTo(w * 0.55, h * 0.97, w, h * 0.84)
        ..lineTo(w, h * 0.88)
        ..quadraticBezierTo(w * 0.55, h * 1.0, 0, h * 0.91)
        ..close();
      canvas.drawPath(bottomGreen, Paint()..color = AppColors.green);

      final bottomBlue = Path()
        ..moveTo(0, h * 0.91)
        ..quadraticBezierTo(w * 0.55, h * 1.0, w, h * 0.88)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(bottomBlue, Paint()..color = AppColors.blue);
    } else {
      // Top-right: blue wave + green stripe
      final blue = Path()
        ..moveTo(w * 0.45, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h * 0.14)
        ..quadraticBezierTo(w * 0.7, h * 0.04, w * 0.45, 0)
        ..close();
      canvas.drawPath(blue, Paint()..color = AppColors.blue);

      final green = Path()
        ..moveTo(w * 0.45, 0)
        ..quadraticBezierTo(w * 0.7, h * 0.04, w, h * 0.14)
        ..lineTo(w, h * 0.165)
        ..quadraticBezierTo(w * 0.68, h * 0.06, w * 0.37, 0)
        ..close();
      canvas.drawPath(green, Paint()..color = AppColors.green);
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) => old.style != style;
}
