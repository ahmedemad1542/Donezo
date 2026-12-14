
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 96,
    this.color,
    this.checkProgress = 1,
  });

  final double size;
  final Color? color;
  final double checkProgress;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _AppLogoPainter(
          color: color ?? Theme.of(context).colorScheme.primary,
          checkProgress: checkProgress.clamp(0.0, 1.0).toDouble(),
        ),
      ),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  const _AppLogoPainter({
    required this.color,
    required this.checkProgress,
  });

  final Color color;
  final double checkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw the outer square.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          width * 0.227,
          height * 0.227,
          width * 0.547,
          height * 0.547,
        ),
        Radius.circular(width * 0.117),
      ),
      paint,
    );

    // Draw the checkmark only when animation starts.
    if (checkProgress <= 0) return;

    final check = Path()
      ..moveTo(width * 0.387, height * 0.508)
      ..lineTo(width * 0.473, height * 0.594)
      ..lineTo(width * 0.637, height * 0.414);

    for (final metric in check.computeMetrics()) {
      final animatedPath = metric.extractPath(
        0,
        metric.length * checkProgress,
      );

      canvas.drawPath(animatedPath, paint);
    }
  }

  @override
  bool shouldRepaint(_AppLogoPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.checkProgress != checkProgress;
  }
}
