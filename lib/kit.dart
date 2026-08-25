import 'package:flutter/material.dart';

import 'theme.dart';

/// A celebration kit — the palette the figure is painted with.
///
/// Colours only. The figure's geometry never changes, which is what keeps
/// it clear of any real club's identity: no crest, no number, no stripe
/// pattern. See docs/LIKENESS.md.
class Kit {
  const Kit({
    required this.id,
    required this.name,
    required this.kit,
    required this.kitDark,
    required this.shorts,
    required this.bootFlash,
    required this.glow,
    required this.unlocksAt,
    this.body = const Color(0xFFF0E0CE),
    this.hair = const Color(0xFF2B313D),
    this.boot = const Color(0xFF2A3140),
    this.bootSole = const Color(0xFF5A6474),
    this.shade = const Color(0x2E060A12),
  });

  final String id;
  final String name;

  /// Skin and the parts of the figure the kit does not cover.
  final Color body;
  final Color hair;

  /// Jersey and socks.
  final Color kit;

  /// Collar, hem and sock bands.
  final Color kitDark;
  final Color shorts;
  final Color boot;
  final Color bootFlash;
  final Color bootSole;

  /// The core shadow. Flat, and painted over everything.
  final Color shade;

  /// Drives the floodlight bloom, the shockwave and the shout, so the
  /// whole celebration takes the kit's colour.
  final Color glow;

  /// Total celebrations needed before this kit becomes selectable.
  final int unlocksAt;

  bool isUnlocked(int total) => total >= unlocksAt;

  String get requirement => unlocksAt == 0 ? 'Free' : 'Unlocked at $unlocksAt';

  /// Looks up the colour for a [FigurePart] token.
  Color colourFor(String token) => switch (token) {
        'body' => body,
        'hair' => hair,
        'kit' => kit,
        'kitDark' => kitDark,
        'shorts' => shorts,
        'boot' => boot,
        'bootFlash' => bootFlash,
        'bootSole' => bootSole,
        'shade' => shade,
        _ => throw ArgumentError('no kit colour for "$token"'),
      };
}

const kits = <Kit>[
  Kit(
    id: 'home',
    name: 'Home',
    kit: SuiiColors.gold,
    kitDark: Color(0xFFC79E0C),
    shorts: SuiiColors.ink,
    bootFlash: SuiiColors.gold,
    glow: SuiiColors.gold,
    unlocksAt: 0,
  ),
  Kit(
    id: 'away',
    name: 'Away',
    kit: Color(0xFFE8EEF8),
    kitDark: Color(0xFFAEBACB),
    shorts: Color(0xFF2B3242),
    bootFlash: Color(0xFFE8EEF8),
    glow: Color(0xFFCBD8EC),
    unlocksAt: 0,
  ),
  Kit(
    id: 'night',
    name: 'Night',
    kit: Color(0xFF7C6CFF),
    kitDark: Color(0xFF5647C7),
    shorts: Color(0xFF1B1B2E),
    bootFlash: Color(0xFF9C8FFF),
    glow: Color(0xFF9C8FFF),
    shade: Color(0x33060A12),
    unlocksAt: 100,
  ),
  Kit(
    id: 'champion',
    name: 'Champion',
    kit: SuiiColors.pitch,
    kitDark: Color(0xFF14A35B),
    shorts: SuiiColors.ink,
    bootFlash: SuiiColors.pitch,
    glow: SuiiColors.pitch,
    unlocksAt: 500,
  ),
];

Kit kitById(String id) => kits.firstWhere((kit) => kit.id == id, orElse: () => kits.first);
