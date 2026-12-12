import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

Path jerseyPath(Size s) {
  final w = s.width;
  final h = s.height;
  final path = Path()
    ..moveTo(0.355 * w, 0.085 * h)
    ..quadraticBezierTo(0.5 * w, 0.20 * h, 0.645 * w, 0.085 * h)
    ..lineTo(0.80 * w, 0.145 * h)
    ..quadraticBezierTo(0.92 * w, 0.20 * h, 0.985 * w, 0.375 * h)
    ..lineTo(0.845 * w, 0.475 * h)
    ..lineTo(0.815 * w, 0.90 * h)
    ..quadraticBezierTo(0.815 * w, 0.965 * h, 0.745 * w, 0.965 * h)
    ..lineTo(0.255 * w, 0.965 * h)
    ..quadraticBezierTo(0.185 * w, 0.965 * h, 0.185 * w, 0.90 * h)
    ..lineTo(0.155 * w, 0.475 * h)
    ..lineTo(0.015 * w, 0.375 * h)
    ..quadraticBezierTo(0.08 * w, 0.20 * h, 0.20 * w, 0.145 * h)
    ..close();
  return path;
}

class JerseyPainter extends CustomPainter {
  JerseyPainter({
    required this.kit,
    required this.number,
    this.numberScale = 0.40,
    this.showNumber = true,
    this.striped = false,
  });

  final Kit kit;
  final int number;
  final double numberScale;
  final bool showNumber;
  final bool striped;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final primary = Color(kit.primary);
    final secondary = Color(kit.secondary);
    final ink = Color(kit.text);
    final path = jerseyPath(size);

    // Contact shadow on the grass.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.99), width: w * 0.62, height: h * 0.10),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.035),
    );

    canvas.drawPath(
      path.shift(Offset(0, h * 0.018)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.05),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [shade(primary, 0.14), primary, shade(primary, -0.16)],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.save();
    canvas.clipPath(path);

    if (striped) {
      final stripe = Paint()..color = secondary.withValues(alpha: 0.85);
      for (var i = -1; i < 4; i++) {
        final x = w * (0.12 + i * 0.26);
        canvas.drawRect(Rect.fromLTWH(x, 0, w * 0.11, h), stripe);
      }
    }

    // Fold shading down the middle and at the sides.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, 0, w * 0.08, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: 0.0),
            Colors.black.withValues(alpha: 0.10),
            Colors.black.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(w * 0.46, 0, w * 0.08, h)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.16),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Sleeve cuffs.
    final cuff = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.055
      ..strokeCap = StrokeCap.round
      ..color = secondary;
    canvas.drawLine(Offset(w * 0.045, h * 0.365), Offset(w * 0.155, h * 0.445), cuff);
    canvas.drawLine(Offset(w * 0.955, h * 0.365), Offset(w * 0.845, h * 0.445), cuff);

    canvas.restore();

    // Collar.
    final collar = Path()
      ..moveTo(w * 0.345, h * 0.075)
      ..quadraticBezierTo(w * 0.5, h * 0.215, w * 0.655, h * 0.075)
      ..lineTo(w * 0.615, h * 0.030)
      ..quadraticBezierTo(w * 0.5, h * 0.150, w * 0.385, h * 0.030)
      ..close();
    canvas.drawPath(collar, Paint()..color = secondary);

    // Outline.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.8, w * 0.012)
        ..color = Colors.black.withValues(alpha: 0.22),
    );

    if (showNumber) {
      final painter = TextPainter(
        text: TextSpan(
          text: '$number',
          style: TextStyle(
            fontFamily: 'Anton',
            fontSize: h * numberScale,
            color: ink,
            height: 1.0,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.35),
                offset: Offset(0, h * 0.012),
                blurRadius: h * 0.02,
              ),
            ],
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset((w - painter.width) / 2, h * 0.585 - painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant JerseyPainter old) =>
      old.kit.primary != kit.primary ||
      old.kit.secondary != kit.secondary ||
      old.number != number ||
      old.striped != striped;
}

/// Circular player photo with a ring, used above the shirt.
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar({
    super.key,
    required this.path,
    required this.size,
    this.ring = 2.0,
    this.ringColor = Colors.white,
    this.initials,
  });

  final String? path;
  final double size;
  final double ring;
  final Color ringColor;
  final String? initials;

  @override
  Widget build(BuildContext context) {
    final p = path;
    final isFile = p != null && !p.startsWith('memory://') && p.isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: ring),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipOval(
        child: isFile
            ? Image.file(
                File(p),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [shade(XI.surface2, 0.10), XI.surface],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        (initials == null || initials!.isEmpty) ? '?' : initials!,
        style: TextStyle(
          fontFamily: 'Anton',
          fontSize: size * 0.38,
          color: XI.muted,
        ),
      ),
    );
  }
}
