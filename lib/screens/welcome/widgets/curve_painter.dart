import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class CurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path()
      ..moveTo(0, size.height * .32)
      ..cubicTo(size.width * .55, size.height * .15, size.width * .95,
          size.height * .35, size.width * .6, size.height * .55)
      ..cubicTo(size.width * .35, size.height * .7, size.width * .95,
          size.height * .6, size.width, size.height * .72);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
