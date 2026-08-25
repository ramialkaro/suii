import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit.dart';
import '../theme.dart';
import 'celebrant.dart';

/// The pitch. The whole surface is the button.
///
/// One controller drives the entire celebration so the jump, the turn,
/// the landing, the shockwave and the shout can never drift apart.
class Stage extends StatefulWidget {
  const Stage({
    super.key,
    required this.kit,
    required this.combo,
    required this.onCelebrate,
    this.showHint = true,
  });

  final Kit kit;
  final int combo;
  final VoidCallback onCelebrate;
  final bool showHint;

  @override
  State<Stage> createState() => StageState();
}

class StageState extends State<Stage> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1000);

  /// The frame the boots hit the turf, as a fraction of the timeline.
  static const _impact = 0.62;

  static const _figureHeight = 232.0;

  late final AnimationController _controller = AnimationController(vsync: this, duration: _duration);
  final _sparks = List.generate(12, (i) => _Spark.forIndex(i));
  bool _hasCelebrated = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void trigger() {
    if (_controller.isAnimating && _controller.value < _impact) return;
    setState(() => _hasCelebrated = true);
    widget.onCelebrate();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => trigger(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return Transform.translate(
            offset: reduceMotion ? Offset.zero : _shake(t),
            child: Stack(
              alignment: Alignment.center,
              children: [
                _turf(),
                _glow(),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _EffectsPainter(
                      progress: t,
                      impact: _impact,
                      combo: widget.combo,
                      sparks: _sparks,
                      colour: widget.kit.glow,
                      enabled: !reduceMotion,
                    ),
                  ),
                ),
                _figure(t, reduceMotion),
                _shout(t),
                if (widget.showHint && !_hasCelebrated) _hint(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Turf: the horizon sits below the hips so the figure stands *on* it.
  Widget _turf() => Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: 0.26,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  SuiiColors.pitch.withValues(alpha: 0),
                  SuiiColors.pitch.withValues(alpha: 0.14),
                  SuiiColors.pitch.withValues(alpha: 0.04),
                ],
                stops: const [0, 0.5, 1],
              ),
              border: Border(top: BorderSide(color: SuiiColors.pitch.withValues(alpha: 0.14))),
            ),
          ),
        ),
      );

  Widget _glow() => Align(
        alignment: const Alignment(0, 0.35),
        child: AnimatedOpacity(
          opacity: _hasCelebrated ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [widget.kit.glow.withValues(alpha: 0.28), widget.kit.glow.withValues(alpha: 0)],
                stops: const [0, 0.68],
              ),
            ),
          ),
        ),
      );

  Widget _figure(double t, bool reduceMotion) {
    final lift = reduceMotion ? 0.0 : _lift(t);
    final squashY = reduceMotion ? 1.0 : _squashY(t);
    final turn = reduceMotion ? 0.0 : _turn(t);
    final lean = reduceMotion ? 0.0 : _lean(t);

    return Align(
      alignment: const Alignment(0, 0.52),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: Offset(0, lift),
            child: Transform.rotate(
              angle: lean,
              alignment: Alignment.bottomCenter,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(_turnWidth(turn) * (2 - squashY), squashY, 1),
                child: Celebrant(kit: widget.kit, height: _figureHeight),
              ),
            ),
          ),
          Transform.scale(
            scaleX: reduceMotion ? 1 : _shadowScale(t),
            child: CustomPaint(
              size: const Size(_figureHeight * Celebrant.aspect * 0.86, 24),
              painter: _ShadowPainter(alpha: reduceMotion ? 0.5 : _shadowAlpha(t)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shout(double t) {
    final local = ((t - 0.54) / 0.42).clamp(0.0, 1.0);
    if (local <= 0 || local >= 1) return const SizedBox.shrink();
    final opacity = local < 0.16 ? local / 0.16 : (local > 0.72 ? (1 - local) / 0.28 : 1.0);
    final scale = 0.5 + Curves.easeOutBack.transform(math.min(local / 0.2, 1)) * 0.5;
    return Align(
      alignment: const Alignment(0, -0.42),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: scale * (1 + math.min(widget.combo, 8) * 0.06),
          child: Text(
            'SUII!',
            style: TextStyle(
              fontFamily: 'Anton',
              fontSize: 56,
              height: 1,
              letterSpacing: 1,
              color: widget.kit.glow,
              shadows: [BoxShadow(color: widget.kit.glow.withValues(alpha: 0.6), blurRadius: 40)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hint(BuildContext context) => Align(
        alignment: const Alignment(0, 0.9),
        child: Text('TAP THE PITCH', style: Theme.of(context).textTheme.labelSmall),
      );

  // ── Timeline ────────────────────────────────────────────────────
  // Crouch, launch, turn at the apex, land heavy, settle.

  double _lift(double t) {
    if (t < 0.13) return _lerp(0, 7, t / 0.13);
    if (t < 0.5) return _lerp(7, -78, Curves.easeOutQuad.transform((t - 0.13) / 0.37));
    if (t < _impact) return _lerp(-78, 0, Curves.easeInQuad.transform((t - 0.5) / (_impact - 0.5)));
    return 0;
  }

  double _squashY(double t) {
    if (t < 0.13) return _lerp(1, 0.86, t / 0.13);
    if (t < 0.5) return _lerp(0.86, 1.08, (t - 0.13) / 0.37);
    if (t < _impact) return 1.04;
    if (t < 0.74) return _lerp(1.04, 0.8, (t - _impact) / (0.74 - _impact));
    if (t < 0.86) return _lerp(0.8, 1.05, (t - 0.74) / 0.12);
    return _lerp(1.05, 1, (t - 0.86) / 0.14);
  }

  double _turn(double t) {
    final local = ((t - 0.16) / 0.58).clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(local) * 2 * math.pi;
  }

  /// Horizontal scale for the mid-air turn.
  ///
  /// A flat cutout rotated in Y goes edge-on twice per revolution and
  /// briefly looks like a sheet of paper. Flooring the width keeps the
  /// figure solid while still reading as a full turn; the sign flip is
  /// what sells the direction change.
  static double _turnWidth(double turn) {
    final cosine = math.cos(turn);
    const floor = 0.45;
    return cosine.abs() < floor ? (cosine.isNegative ? -floor : floor) : cosine;
  }

  /// A little athletic lean through the flight, upright again on landing.
  double _lean(double t) {
    if (t >= _impact) return 0;
    final local = (t / _impact).clamp(0.0, 1.0);
    return math.sin(local * math.pi) * 0.14;
  }

  double _shadowScale(double t) {
    if (t < 0.5) return _lerp(1, 0.5, t / 0.5);
    if (t < _impact) return _lerp(0.5, 1.3, (t - 0.5) / (_impact - 0.5));
    return _lerp(1.3, 1, ((t - _impact) / 0.2).clamp(0.0, 1.0));
  }

  double _shadowAlpha(double t) => t < 0.5 ? _lerp(0.55, 0.22, t / 0.5) : 0.55;

  Offset _shake(double t) {
    final local = ((t - _impact) / 0.14).clamp(0.0, 1.0);
    if (local <= 0 || local >= 1) return Offset.zero;
    final decay = 1 - local;
    return Offset(math.sin(local * math.pi * 5) * 3 * decay, math.cos(local * math.pi * 4) * 4 * decay);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// A blurred pool rather than a filled shape — a hard edge under the
/// boots reads as a bar, not a shadow.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter({required this.alpha});

  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.72,
        height: size.height * 0.5,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.alpha != alpha;
}

class _Spark {
  const _Spark(this.angle, this.distance, this.size, this.delay);

  factory _Spark.forIndex(int i) {
    // Fixed per-index values, so the burst is identical every time and
    // the widget never needs a random source at paint time.
    final spread = math.pi * (i + 0.5) / 12 + math.pi;
    return _Spark(spread, 78 + (i % 5) * 16, 3.0 + (i % 3), (i % 4) * 0.03);
  }

  final double angle;
  final double distance;
  final double size;
  final double delay;
}

class _EffectsPainter extends CustomPainter {
  const _EffectsPainter({
    required this.progress,
    required this.impact,
    required this.combo,
    required this.sparks,
    required this.colour,
    required this.enabled,
  });

  final double progress;
  final double impact;
  final int combo;
  final List<_Spark> sparks;
  final Color colour;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    if (!enabled) return;
    final local = ((progress - impact) / (1 - impact)).clamp(0.0, 1.0);
    if (local <= 0 || local >= 1) return;

    final ground = Offset(size.width / 2, size.height * 0.81);

    // Shockwave: leaves the boots the instant they hit.
    final eased = Curves.easeOutCubic.transform(local);
    canvas.drawCircle(
      ground,
      12 + eased * (120 + math.min(combo, 8) * 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - eased)
        ..color = colour.withValues(alpha: 0.85 * (1 - eased)),
    );

    final sparkPaint = Paint()..color = colour;
    for (final spark in sparks) {
      final t = ((local - spark.delay) / (1 - spark.delay)).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      final travel = Curves.easeOutCubic.transform(t);
      final position = ground +
          Offset(math.cos(spark.angle) * spark.distance * travel,
              math.sin(spark.angle) * spark.distance * travel + 46 * travel * travel);
      sparkPaint.color = colour.withValues(alpha: 1 - t);
      canvas.drawCircle(position, spark.size * (1 - t), sparkPaint);
    }
  }

  @override
  bool shouldRepaint(_EffectsPainter old) => old.progress != progress || old.colour != colour;
}
