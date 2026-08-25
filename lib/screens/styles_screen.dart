import 'package:flutter/material.dart';

import '../celebration_store.dart';
import '../kit.dart';
import '../theme.dart';
import '../widgets/celebrant.dart';

/// Kit picker. Locked kits show what they cost in celebrations, so the
/// progress bar is the only monetisation-shaped thing in the app.
class StylesScreen extends StatelessWidget {
  const StylesScreen({super.key, required this.store});

  final CelebrationStore store;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
        children: [
          Text('STYLES', style: text.labelSmall),
          const SizedBox(height: 6),
          const Text('A kit for every night.',
              style: TextStyle(fontFamily: 'Anton', fontSize: 34, height: 1.05, color: SuiiColors.ink)),
          const SizedBox(height: 10),
          Text('Free kits to start with. More unlock as your total climbs.', style: text.bodyMedium),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.78,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final kit in kits)
                _KitCard(
                  kit: kit,
                  selected: kit.id == store.kitId,
                  unlocked: kit.isUnlocked(store.total),
                  total: store.total,
                  onTap: () => store.selectKit(kit.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KitCard extends StatelessWidget {
  const _KitCard({
    required this.kit,
    required this.selected,
    required this.unlocked,
    required this.total,
    required this.onTap,
  });

  final Kit kit;
  final bool selected;
  final bool unlocked;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SuiiColors.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? kit.glow : SuiiColors.line, width: selected ? 2 : 1),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.45),
                    radius: 0.9,
                    colors: [kit.glow.withValues(alpha: unlocked ? 0.26 : 0.08), Colors.transparent],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.3),
              child: Opacity(
                opacity: unlocked ? 1 : 0.3,
                child: Celebrant(kit: kit, height: 108),
              ),
            ),
            if (!unlocked)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: SuiiColors.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('$total / ${kit.unlocksAt}',
                      style: const TextStyle(fontFamily: '', fontSize: 11, color: SuiiColors.dim)),
                ),
              ),
            if (selected)
              Positioned(
                top: 12,
                right: 12,
                child: Icon(Icons.check_circle_rounded, size: 20, color: kit.glow),
              ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(kit.name, style: text.titleMedium),
                  const SizedBox(height: 3),
                  Text(unlocked ? (selected ? 'Wearing' : 'Tap to wear') : kit.requirement,
                      style: text.bodySmall?.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
