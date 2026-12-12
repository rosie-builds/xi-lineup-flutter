import 'dart:math';

import 'package:flutter/material.dart';

/// A painted grass pitch: mowing stripes, blade texture, chalk lines, goals.
class PitchPainter extends CustomPainter {
  PitchPainter({this.seed = 17, this.corner = 20});

  final int seed;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final rnd = Random(seed);

    final clip = RRect.fromRectAndRadius(rect, Radius.circular(corner));
    canvas.save();
    canvas.clipRRect(clip);

    // Base grass.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3F9149), Color(0xFF2E7A39), Color(0xFF1F5B2C)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(rect),
    );

    // Mowing stripes.
    const stripes = 9;
    final sw = w / stripes;
    for (var i = 0; i < stripes; i++) {
      if (i.isEven) continue;
      final r = Rect.fromLTWH(i * sw, 0, sw, h);
      canvas.drawRect(r, Paint()..color = Colors.white.withValues(alpha: 0.062));
      canvas.drawRect(r, Paint()..color = const Color(0xFF0B3D1C).withValues(alpha: 0.055));
    }

    // Light wash from the top-left floodlight.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.55, -0.85),
          radius: 1.35,
          colors: [Colors.white.withValues(alpha: 0.13), Colors.transparent],
          stops: const [0.0, 0.75],
        ).createShader(rect),
    );

    // Grass blade texture.
    final blade = Paint()
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final count = (w * h / 52).clamp(900, 7000).toInt();
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final len = 1.4 + rnd.nextDouble() * 4.2;
      final dark = rnd.nextBool();
      blade.color = (dark ? const Color(0xFF0E4A22) : const Color(0xFF7CC77E))
          .withValues(alpha: 0.045 + rnd.nextDouble() * 0.075);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + (rnd.nextDouble() - 0.5) * 2.2, y - len),
        blade,
      );
    }

    // Chalk lines.
    final m = w * 0.042;
    final field = Rect.fromLTWH(m, m, w - 2 * m, h - 2 * m);
    final lineWidth = max(1.15, w * 0.0042);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.80);
    final faint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth * 1.9
      ..color = Colors.black.withValues(alpha: 0.10);

    void stroke(Path p) {
      canvas.drawPath(p, faint);
      canvas.drawPath(p, line);
    }

    stroke(Path()..addRect(field));
    stroke(Path()..moveTo(field.left, field.center.dy)..lineTo(field.right, field.center.dy));

    final centerR = field.width * 0.135;
    stroke(Path()..addOval(Rect.fromCircle(center: field.center, radius: centerR)));
    canvas.drawCircle(
      field.center,
      max(1.5, w * 0.0055),
      Paint()..color = Colors.white.withValues(alpha: 0.82),
    );

    // Penalty and goal areas.
    final boxW = field.width * 0.60;
    final boxH = field.height * 0.150;
    final topBox = Rect.fromLTWH(field.center.dx - boxW / 2, field.top, boxW, boxH);
    final botBox = Rect.fromLTWH(field.center.dx - boxW / 2, field.bottom - boxH, boxW, boxH);
    stroke(Path()..addRect(topBox));
    stroke(Path()..addRect(botBox));

    final gaW = field.width * 0.27;
    final gaH = field.height * 0.055;
    stroke(Path()..addRect(Rect.fromLTWH(field.center.dx - gaW / 2, field.top, gaW, gaH)));
    stroke(Path()..addRect(Rect.fromLTWH(field.center.dx - gaW / 2, field.bottom - gaH, gaW, gaH)));

    // Penalty spots and arcs.
    final spotTop = Offset(field.center.dx, field.top + boxH * 0.66);
    final spotBot = Offset(field.center.dx, field.bottom - boxH * 0.66);
    canvas.drawCircle(spotTop, max(1.4, w * 0.005), Paint()..color = Colors.white.withValues(alpha: 0.8));
    canvas.drawCircle(spotBot, max(1.4, w * 0.005), Paint()..color = Colors.white.withValues(alpha: 0.8));
    stroke(Path()..addArc(Rect.fromCircle(center: spotTop, radius: centerR), 0.36, pi - 0.72));
    stroke(Path()..addArc(Rect.fromCircle(center: spotBot, radius: centerR), pi + 0.36, pi - 0.72));

    // Corner arcs.
    final cr = field.width * 0.026;
    stroke(Path()..addArc(Rect.fromLTWH(field.left, field.top, cr * 2, cr * 2), 0, pi / 2));
    stroke(Path()..addArc(Rect.fromLTWH(field.right - cr * 2, field.top, cr * 2, cr * 2), pi / 2, pi / 2));
    stroke(Path()..addArc(Rect.fromLTWH(field.left, field.bottom - cr * 2, cr * 2, cr * 2), -pi / 2, pi / 2));
    stroke(Path()..addArc(Rect.fromLTWH(field.right - cr * 2, field.bottom - cr * 2, cr * 2, cr * 2), pi, pi / 2));

    // Goals with netting, drawn in the margin.
    _goal(canvas, field, m, lineWidth, top: true);
    _goal(canvas, field, m, lineWidth, top: false);

    // Edge shadow + vignette.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.92,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.30)],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.16),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.10),
          ],
          stops: const [0.0, 0.18, 1.0],
        ).createShader(rect),
    );

    canvas.restore();

    // Rounded border so the pitch reads as a card.
    canvas.drawRRect(
      clip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  void _goal(Canvas canvas, Rect field, double m, double lineWidth, {required bool top}) {
    final goalW = field.width * 0.115;
    final depth = m * 0.62;
    final rect = Rect.fromLTWH(
      field.center.dx - goalW / 2,
      top ? field.top - depth : field.bottom,
      goalW,
      depth,
    );
    final post = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.4, lineWidth * 1.5)
      ..color = Colors.white.withValues(alpha: 0.85);
    final net = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = Colors.white.withValues(alpha: 0.32);
    canvas.drawRect(rect, post);
    for (var i = 1; i < 5; i++) {
      final x = rect.left + rect.width * i / 5;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), net);
    }
    for (var i = 1; i < 3; i++) {
      final y = rect.top + rect.height * i / 3;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), net);
    }
  }

  @override
  bool shouldRepaint(covariant PitchPainter old) => old.seed != seed || old.corner != corner;
}
