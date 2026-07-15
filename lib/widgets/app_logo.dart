import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:smartage/theme/app_theme.dart';

/// The Smart Age brand mark: an hourglass glyph with a spark,
/// set on an indigo -> violet gradient squircle.
///
/// The same design is used for the Android launcher icon, so the
/// in-app branding and the home-screen icon always match.
class AppLogoMark extends StatelessWidget {
  final double size;
  final bool withShadow;

  const AppLogoMark({super.key, this.size = 96, this.withShadow = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: withShadow
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.4),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: CustomPaint(painter: _HourglassGlyphPainter()),
    );
  }
}

class _HourglassGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final white = Paint()..color = Colors.white;
    final soft = Paint()..color = Colors.white.withValues(alpha: 0.55);

    // Top and bottom frame bars
    final barWidth = s * 0.46;
    final barHeight = s * 0.055;
    for (final y in [s * 0.245, s * 0.755]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(s * 0.5, y), width: barWidth, height: barHeight),
          Radius.circular(barHeight),
        ),
        white,
      );
    }

    // Hourglass outline: two bulbs pinched at the middle
    final glass = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = s * 0.34;
    final right = s * 0.66;
    final top = s * 0.30;
    final bottom = s * 0.70;
    final midY = s * 0.5;
    final waist = s * 0.035;

    final path = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..quadraticBezierTo(s * 0.63, s * 0.42, s * 0.5 + waist, midY)
      ..quadraticBezierTo(s * 0.63, s * 0.58, right, bottom)
      ..lineTo(left, bottom)
      ..quadraticBezierTo(s * 0.37, s * 0.58, s * 0.5 - waist, midY)
      ..quadraticBezierTo(s * 0.37, s * 0.42, left, top)
      ..close();
    canvas.drawPath(path, glass);

    // Sand: filled mound in the lower bulb + a falling grain
    final sand = Path()
      ..moveTo(s * 0.5, s * 0.56)
      ..lineTo(s * 0.595, bottom - s * 0.035)
      ..lineTo(s * 0.405, bottom - s * 0.035)
      ..close();
    canvas.drawPath(sand, white);
    canvas.drawCircle(Offset(s * 0.5, s * 0.535), s * 0.016, soft);

    // Sparks
    _drawSpark(canvas, Offset(s * 0.785, s * 0.20), s * 0.082, white);
    _drawSpark(canvas, Offset(s * 0.225, s * 0.795), s * 0.048, soft);
  }

  /// Four-point star made of quadratic curves.
  void _drawSpark(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()..moveTo(c.dx + r, c.dy);
    for (int i = 0; i < 4; i++) {
      final mid = i * math.pi / 2 + math.pi / 4;
      final next = (i + 1) * math.pi / 2;
      path.quadraticBezierTo(
        c.dx + r * 0.2 * math.cos(mid),
        c.dy + r * 0.2 * math.sin(mid),
        c.dx + r * math.cos(next),
        c.dy + r * math.sin(next),
      );
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
