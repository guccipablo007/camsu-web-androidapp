import 'package:flutter/material.dart';
import '../constants.dart';

class BackgroundShapes extends StatelessWidget {
  const BackgroundShapes({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _ShapesPainter(),
      ),
    );
  }
}

class _ShapesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Top Left Green Blob
    paint.color = AppColors.primary;
    final path1 = Path();
    path1.moveTo(0, size.height * 0.4);
    path1.quadraticBezierTo(
        size.width * 0.2, size.height * 0.45, size.width * 0.5, size.height * 0.3);
    path1.quadraticBezierTo(
        size.width * 0.8, size.height * 0.15, size.width * 0.6, 0);
    path1.lineTo(0, 0);
    path1.close();
    canvas.drawPath(path1, paint);

    // Bottom Left Light Green Blob
    paint.color = AppColors.secondary;
    final path2 = Path();
    path2.moveTo(0, size.height * 0.6);
    path2.quadraticBezierTo(
        size.width * 0.1, size.height * 0.55, size.width * 0.3, size.height * 0.65);
    path2.quadraticBezierTo(
        size.width * 0.4, size.height * 0.8, 0, size.height * 0.9);
    path2.close();
    canvas.drawPath(path2, paint);
    
    // Top Right small accent (optional, keeping it simple for now)
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
