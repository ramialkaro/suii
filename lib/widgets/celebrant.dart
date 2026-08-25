import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit.dart';

/// The celebrant: a stylized figure with no face, hair, number or crest.
///
/// Drawn from scratch on a 120 × 182 grid so it scales cleanly from a
/// 44 px kit swatch to a full-screen celebration. Deliberately not a
/// likeness of any real person.
class Celebrant extends StatelessWidget {
  const Celebrant({super.key, required this.kit, this.height = 220});

  final Kit kit;
  final double height;

  static const gridWidth = 120.0;
  static const gridHeight = 182.0;
  static const aspect = gridWidth / gridHeight;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: height * aspect,
        child: CustomPaint(painter: _CelebrantPainter(kit)),
      );
}

class _CelebrantPainter extends CustomPainter {
  const _CelebrantPainter(this.kit);

  final Kit kit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / Celebrant.gridWidth, size.height / Celebrant.gridHeight);

    final limb = Paint()
      ..color = kit.body
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fillBody = Paint()..color = kit.body;
    final fillShirt = Paint()..color = kit.shirt;

    // Legs and arms sit behind the torso so the joins never show.
    limb.strokeWidth = 12;
    canvas.drawPath(_polyline(const [Offset(51, 98), Offset(46, 138), Offset(42, 172)]), limb);
    canvas.drawPath(_polyline(const [Offset(69, 98), Offset(74, 138), Offset(78, 172)]), limb);
    limb.strokeWidth = 9.5;
    canvas.drawPath(_polyline(const [Offset(47, 46), Offset(37, 72), Offset(33.5, 95)]), limb);
    canvas.drawPath(_polyline(const [Offset(73, 46), Offset(83, 72), Offset(86.5, 95)]), limb);

    _boot(canvas, fillShirt, const Offset(39, 175), -7);
    _boot(canvas, fillShirt, const Offset(81, 175), 7);

    canvas.drawCircle(const Offset(60, 21), 11.5, fillBody);
    canvas.drawRect(const Rect.fromLTWH(56, 31, 8, 6), fillBody);
    canvas.drawPath(_shirt(), fillShirt);
    canvas.drawPath(_shorts(), fillBody);
    canvas.restore();
  }

  Path _polyline(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  void _boot(Canvas canvas, Paint paint, Offset centre, double degrees) {
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(degrees * math.pi / 180)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 19, height: 9.2), paint)
      ..restore();
  }

  Path _shirt() => Path()
    ..moveTo(60, 34)
    ..cubicTo(51.6, 34, 45.4, 36.6, 41.8, 39.7)
    ..cubicTo(39.9, 41.3, 39.0, 43.1, 39.0, 45.0)
    ..lineTo(40.4, 87.6)
    ..cubicTo(40.4, 89.9, 42.3, 91.7, 44.6, 91.7)
    ..lineTo(75.4, 91.7)
    ..cubicTo(77.7, 91.7, 79.6, 89.9, 79.6, 87.6)
    ..lineTo(81.0, 45.0)
    ..cubicTo(81.0, 43.1, 80.1, 41.3, 78.2, 39.7)
    ..cubicTo(74.6, 36.6, 68.4, 34, 60, 34)
    ..close();

  Path _shorts() => Path()
    ..moveTo(40.6, 86)
    ..lineTo(79.4, 86)
    ..lineTo(78.0, 106.2)
    ..cubicTo(77.9, 107.9, 76.5, 109.2, 74.8, 109.2)
    ..lineTo(45.2, 109.2)
    ..cubicTo(43.5, 109.2, 42.1, 107.9, 42.0, 106.2)
    ..close();

  @override
  bool shouldRepaint(_CelebrantPainter old) => old.kit != kit;
}
