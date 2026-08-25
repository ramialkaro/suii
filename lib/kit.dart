import 'package:flutter/material.dart';

import 'theme.dart';

/// A celebration kit. Colours only — the figure itself never changes,
/// so nothing here can drift towards resembling a real person or club.
class Kit {
  const Kit({
    required this.id,
    required this.name,
    required this.shirt,
    required this.body,
    required this.glow,
    required this.unlocksAt,
  });

  final String id;
  final String name;
  final Color shirt;
  final Color body;
  final Color glow;

  /// Total celebrations needed before this kit becomes selectable.
  final int unlocksAt;

  bool isUnlocked(int total) => total >= unlocksAt;

  String get requirement => unlocksAt == 0 ? 'Free' : 'Unlocked at $unlocksAt';
}

const kits = <Kit>[
  Kit(
    id: 'home',
    name: 'Home',
    shirt: SuiiColors.gold,
    body: SuiiColors.ink,
    glow: SuiiColors.gold,
    unlocksAt: 0,
  ),
  Kit(
    id: 'away',
    name: 'Away',
    shirt: Color(0xFFE8EEF8),
    body: Color(0xFF9AA6B8),
    glow: Color(0xFFCBD8EC),
    unlocksAt: 0,
  ),
  Kit(
    id: 'night',
    name: 'Night',
    shirt: Color(0xFF7C6CFF),
    body: SuiiColors.ink,
    glow: Color(0xFF9C8FFF),
    unlocksAt: 100,
  ),
  Kit(
    id: 'champion',
    name: 'Champion',
    shirt: SuiiColors.pitch,
    body: SuiiColors.ink,
    glow: SuiiColors.pitch,
    unlocksAt: 500,
  ),
];

Kit kitById(String id) => kits.firstWhere((kit) => kit.id == id, orElse: () => kits.first);
