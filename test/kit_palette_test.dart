import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suii/kit.dart';
import 'package:suii/widgets/figure_parts.dart';

/// The figure's geometry is generated from `tool/figure/figure.js`, but
/// its colours are hand-written in `kit.dart` so they can reference the
/// app's own theme. That split is exactly where the app and the landing
/// page would silently drift apart, so it is pinned here.
void main() {
  test('every kit can colour every part of the figure', () {
    final tokens = figureParts.map((part) => part.token).toSet();

    for (final kit in kits) {
      for (final token in tokens) {
        expect(() => kit.colourFor(token), returnsNormally, reason: '${kit.id} / $token');
      }
    }
  });

  test('an unknown token is refused rather than silently painted', () {
    expect(() => kits.first.colourFor('trousers'), throwsArgumentError);
  });

  test('the Dart palettes match the generated figure source', () {
    final file = File('tool/figure/figure.json');
    expect(file.existsSync(), isTrue, reason: 'run tool/figure/sync_figure.py');

    final palettes = (jsonDecode(file.readAsStringSync()) as Map)['palettes'] as Map;

    for (final kit in kits) {
      final expected = palettes[kit.id] as Map?;
      expect(expected, isNotNull, reason: 'figure.js has no palette for "${kit.id}"');

      // `shade` is an rgba() string in the source; the rest are plain hex.
      for (final entry in expected!.entries) {
        final token = entry.key as String;
        if (token == 'shade') continue;
        expect(
          _hex(kit.colourFor(token)),
          (entry.value as String).toUpperCase(),
          reason: '${kit.id} / $token is out of sync — re-run tool/figure/sync_figure.py '
              'or update lib/kit.dart',
        );
      }
    }
  });
}

String _hex(Color colour) {
  String channel(double value) =>
      (value * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
  return '#${channel(colour.r)}${channel(colour.g)}${channel(colour.b)}';
}
