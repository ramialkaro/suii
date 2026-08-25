import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../celebration_store.dart';
import '../kit.dart';
import '../roar_player.dart';
import '../theme.dart';
import '../widgets/stage.dart';

/// The whole app, really. Everything else is a settings screen.
class CelebrateScreen extends StatefulWidget {
  const CelebrateScreen({super.key, required this.store, required this.roar});

  final CelebrationStore store;
  final RoarPlayer roar;

  @override
  State<CelebrateScreen> createState() => _CelebrateScreenState();
}

class _CelebrateScreenState extends State<CelebrateScreen> {
  /// How long a streak survives without a tap.
  static const _comboWindow = Duration(milliseconds: 2600);

  Timer? _comboTimer;

  @override
  void dispose() {
    _comboTimer?.cancel();
    super.dispose();
  }

  void _celebrate() {
    final combo = widget.store.celebrate();
    _comboTimer?.cancel();
    _comboTimer = Timer(_comboWindow, widget.store.breakCombo);

    if (widget.store.soundOn) unawaited(widget.roar.play(combo: combo));
    if (widget.store.hapticsOn) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final kit = kitById(store.kitId);

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.9),
                radius: 1.1,
                colors: [Color(0xFF17202E), SuiiColors.night],
                stops: [0, 0.62],
              ),
            ),
            child: Stage(kit: kit, combo: store.combo, onCelebrate: _celebrate),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Readout(label: 'TOTAL', value: '${store.total}'),
                    _Readout(
                      label: 'COMBO',
                      value: '${store.combo == 0 ? 1 : store.combo}',
                      prefix: '×',
                      colour: kit.glow,
                      alignEnd: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.label,
    required this.value,
    this.prefix,
    this.colour = SuiiColors.ink,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final String? prefix;
  final Color colour;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (prefix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 2, top: 6),
                  child: Text(
                    prefix!,
                    // Anton has no multiplication sign, so the marker
                    // borrows the platform face.
                    style: TextStyle(
                      fontFamily: '',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colour.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              Text(value, style: TextStyle(fontFamily: 'Anton', fontSize: 34, height: 1, color: colour)),
            ],
          ),
        ],
      );
}
