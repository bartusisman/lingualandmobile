import 'package:flutter/material.dart';

class GridBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          Colors.lightBlue.shade100.withOpacity(0.5) // Light blue grid lines
      ..strokeWidth = 1.0;

    const double gridSpacing = 25.0;

    // Draw vertical lines
    for (double i = gridSpacing; i < size.width; i += gridSpacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    // Draw horizontal lines
    for (double i = gridSpacing; i < size.height; i += gridSpacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // Grid doesn't need to repaint unless its properties change
  }
}
