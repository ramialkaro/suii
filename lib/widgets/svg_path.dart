import 'dart:ui';

/// Parses the subset of SVG path syntax the celebrant uses: moveto,
/// lineto, horizontal/vertical lineto, cubic and quadratic curves, and
/// closepath — absolute and relative.
///
/// The figure is authored as SVG so the app, the landing page and the
/// Figma file can share one geometry (see `tool/figure/`). Rather than
/// take a dependency to render it, the twenty-odd shapes are parsed once
/// at startup and cached as [Path] objects.
///
/// Elliptical arcs (`A`/`a`) and smooth curves (`S`/`T`) are not
/// supported — nothing in the figure needs them, and quietly mis-drawing
/// one would be worse than refusing it.
Path parseSvgPath(String d) {
  final path = Path();
  final tokens = _Tokens(d);

  var current = Offset.zero;
  var subpathStart = Offset.zero;
  var command = '';

  while (tokens.hasMore) {
    final next = tokens.peekCommand();
    if (next != null) {
      command = next;
      tokens.takeCommand();
    } else if (command.isEmpty) {
      throw FormatException('path data must start with a command: $d');
    } else if (command == 'M') {
      // Extra coordinate pairs after a moveto are implicit linetos.
      command = 'L';
    } else if (command == 'm') {
      command = 'l';
    }

    final relative = command.toLowerCase() == command;
    final origin = relative ? current : Offset.zero;

    switch (command.toUpperCase()) {
      case 'M':
        current = origin + tokens.point();
        subpathStart = current;
        path.moveTo(current.dx, current.dy);
      case 'L':
        current = origin + tokens.point();
        path.lineTo(current.dx, current.dy);
      case 'H':
        current = Offset(origin.dx + tokens.number(), current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        current = Offset(current.dx, origin.dy + tokens.number());
        path.lineTo(current.dx, current.dy);
      case 'C':
        final c1 = origin + tokens.point();
        final c2 = origin + tokens.point();
        current = origin + tokens.point();
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, current.dx, current.dy);
      case 'Q':
        final control = origin + tokens.point();
        current = origin + tokens.point();
        path.quadraticBezierTo(control.dx, control.dy, current.dx, current.dy);
      case 'Z':
        path.close();
        current = subpathStart;
      default:
        throw FormatException('unsupported path command "$command" in: $d');
    }
  }

  return path;
}

/// A cursor over path data. SVG allows separators to be commas, spaces,
/// or nothing at all where the sign or decimal point is unambiguous, so
/// numbers are scanned character by character rather than split.
class _Tokens {
  _Tokens(this.source);

  final String source;
  int _index = 0;

  static const _commands = 'MmLlHhVvCcQqZzAaSsTt';

  bool get hasMore {
    _skipSeparators();
    return _index < source.length;
  }

  void _skipSeparators() {
    while (_index < source.length) {
      final code = source.codeUnitAt(_index);
      final isSeparator = code == 0x20 || code == 0x2C || code == 0x0A || code == 0x0D || code == 0x09;
      if (!isSeparator) return;
      _index++;
    }
  }

  String? peekCommand() {
    _skipSeparators();
    if (_index >= source.length) return null;
    final char = source[_index];
    return _commands.contains(char) ? char : null;
  }

  void takeCommand() => _index++;

  double number() {
    _skipSeparators();
    final start = _index;
    if (_index < source.length && (source[_index] == '-' || source[_index] == '+')) _index++;
    while (_index < source.length) {
      final char = source[_index];
      if (char == '.' || (char.codeUnitAt(0) ^ 0x30) <= 9) {
        _index++;
      } else if (char == 'e' || char == 'E') {
        _index++;
        if (_index < source.length && (source[_index] == '-' || source[_index] == '+')) _index++;
      } else {
        break;
      }
    }
    if (start == _index) {
      throw FormatException('expected a number at offset $start in: $source');
    }
    return double.parse(source.substring(start, _index));
  }

  Offset point() => Offset(number(), number());
}
