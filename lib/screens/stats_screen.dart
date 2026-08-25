import 'package:flutter/material.dart';

import '../celebration_store.dart';
import '../theme.dart';

/// Totals and the handful of switches the app has. Everything shown here
/// is read from the device; nothing is fetched and nothing is sent.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.store});

  final CelebrationStore store;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
        children: [
          Text('STATS', style: text.labelSmall),
          const SizedBox(height: 6),
          const Text('Your record.',
              style: TextStyle(fontFamily: 'Anton', fontSize: 34, height: 1.05, color: SuiiColors.ink)),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _Tile(value: '${store.total}', label: 'CELEBRATIONS')),
              const SizedBox(width: 14),
              Expanded(child: _Tile(value: '${store.bestCombo}', label: 'LONGEST COMBO')),
            ],
          ),
          const SizedBox(height: 28),
          Text('SETTINGS', style: text.labelSmall),
          const SizedBox(height: 10),
          _Panel(
            children: [
              SwitchListTile.adaptive(
                value: store.soundOn,
                onChanged: store.setSound,
                title: const Text('Sound', style: TextStyle(fontFamily: '', fontSize: 15, color: SuiiColors.ink)),
                subtitle: Text('The crowd, synthesised on device.', style: text.bodySmall),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              const Divider(height: 1, color: SuiiColors.line),
              SwitchListTile.adaptive(
                value: store.hapticsOn,
                onChanged: store.setHaptics,
                title: const Text('Haptics', style: TextStyle(fontFamily: '', fontSize: 15, color: SuiiColors.ink)),
                subtitle: Text('A kick when the boots land.', style: text.bodySmall),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('PRIVACY', style: text.labelSmall),
          const SizedBox(height: 10),
          _Panel(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Suii has no account, no analytics and makes no network requests. '
                  'Your total, your longest combo and your chosen kit are stored on this '
                  'device only, and deleting the app deletes them.',
                  style: text.bodySmall,
                ),
              ),
              const Divider(height: 1, color: SuiiColors.line),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: const Text('Reset my record',
                    style: TextStyle(fontFamily: '', fontSize: 15, color: SuiiColors.ink)),
                trailing: const Icon(Icons.restart_alt_rounded, color: SuiiColors.dim, size: 20),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Suii is not affiliated with, endorsed by or connected to any football club, '
            'league or player. All artwork and audio are original works.',
            style: text.bodySmall?.copyWith(color: SuiiColors.dim, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SuiiColors.panelHigh,
        title: const Text('Reset your record?',
            style: TextStyle(fontFamily: '', fontSize: 18, color: SuiiColors.ink)),
        content: const Text(
          'Your total and longest combo go back to zero. Kits you have already unlocked will lock again.',
          style: TextStyle(fontFamily: '', fontSize: 14, height: 1.5, color: SuiiColors.muted),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: SuiiColors.gold)),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await store.reset();
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        decoration: BoxDecoration(
          color: SuiiColors.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SuiiColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(fontFamily: 'Anton', fontSize: 40, height: 1, color: SuiiColors.gold)),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SuiiColors.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SuiiColors.line),
        ),
        child: Column(children: children),
      );
}
