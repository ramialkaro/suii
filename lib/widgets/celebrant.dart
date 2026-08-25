import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../kit.dart';
import 'figure_parts.dart';
import 'svg_path.dart';

/// The celebrant.
///
/// Geometry comes from [figureParts], which is generated from
/// `tool/figure/figure.js` — the same source the landing page and the
/// Figma file are built from, so the three can never disagree about the
/// figure. Paths are parsed once and cached; only the fill colours change
/// between kits.
class Celebrant extends StatelessWidget {
  const Celebrant({super.key, required this.kit, this.height = 220});

  final Kit kit;
  final double height;

  static const aspect = figureGridWidth / figureGridHeight;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: height * aspect,
        child: CustomPaint(painter: _CelebrantPainter(kit)),
      );
}

/// Parsing twenty-odd path strings is cheap, but it happens on every
/// frame of the celebration if it is not cached — so it is done once.
final List<({String token, ui.Path path})> _shapes = figureParts
    .map((part) => (token: part.token, path: parseSvgPath(part.path)))
    .toList(growable: false);

class _CelebrantPainter extends CustomPainter {
  const _CelebrantPainter(this.kit);

  final Kit kit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / figureGridWidth, size.height / figureGridHeight);

    final paint = Paint()..isAntiAlias = true;
    for (final shape in _shapes) {
      paint.color = kit.colourFor(shape.token);
      canvas.drawPath(shape.path, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CelebrantPainter old) => old.kit != kit;
}
