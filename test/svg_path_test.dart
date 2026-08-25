import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suii/widgets/figure_parts.dart';
import 'package:suii/widgets/svg_path.dart';

void main() {
  test('absolute and relative commands land in the same place', () {
    final absolute = parseSvgPath('M10 10L30 10L30 30Z');
    final relative = parseSvgPath('m10 10l20 0l0 20z');

    expect(relative.getBounds(), absolute.getBounds());
  });

  test('a repeated coordinate pair after moveto is an implicit lineto', () {
    expect(parseSvgPath('M0 0 10 0 10 10Z').getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
  });

  test('a cubic actually curves rather than cutting the corner', () {
    // Control points (0,20) and (40,20) put the curve's midpoint at
    // (20,15), well short of the hull — a lineto would sit at y = 0.
    final path = parseSvgPath('M0 0C0 20 40 20 40 0Z');

    expect(path.contains(const Offset(20, 14)), isTrue, reason: 'under the curve');
    expect(path.contains(const Offset(20, 16)), isFalse, reason: 'over the curve');
    expect(path.getBounds().left, 0);
    expect(path.getBounds().right, 40);
  });

  test('unsupported commands are refused rather than mis-drawn', () {
    expect(() => parseSvgPath('M0 0A10 10 0 0 0 20 0'), throwsFormatException);
    expect(() => parseSvgPath('10 10'), throwsFormatException);
  });

  test('every figure part parses and sits inside the grid', () {
    expect(figureParts, isNotEmpty);

    for (final part in figureParts) {
      final bounds = parseSvgPath(part.path).getBounds();
      expect(bounds.isEmpty, isFalse, reason: '${part.name} is empty');
      expect(bounds.left, greaterThanOrEqualTo(-1), reason: '${part.name} overflows left');
      expect(bounds.top, greaterThanOrEqualTo(-1), reason: '${part.name} overflows top');
      expect(bounds.right, lessThanOrEqualTo(figureGridWidth + 1), reason: '${part.name} overflows right');
      expect(bounds.bottom, lessThanOrEqualTo(figureGridHeight + 1), reason: '${part.name} overflows bottom');
    }
  });
}
