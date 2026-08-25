import 'package:audioplayers/audioplayers.dart';

/// Plays the bundled celebration sound.
///
/// The asset is synthesised offline by `tool/generate_roar.py`, so there
/// is no sample, no licence and no network request involved. A small
/// pool of players lets rapid combo taps overlap instead of cutting each
/// other off.
class RoarPlayer {
  RoarPlayer({int voices = 3})
      : _players = List.generate(voices, (_) {
          final player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
          player.setPlayerMode(PlayerMode.lowLatency);
          return player;
        });

  static const _asset = 'audio/roar.wav';

  final List<AudioPlayer> _players;
  int _next = 0;

  /// Higher combos come back louder and a touch brighter, which is what
  /// makes a streak feel like it is building.
  Future<void> play({required int combo}) async {
    final player = _players[_next];
    _next = (_next + 1) % _players.length;
    final volume = (0.55 + combo * 0.06).clamp(0.55, 1.0);
    final rate = (1.0 + (combo - 1) * 0.03).clamp(1.0, 1.25);
    try {
      await player.stop();
      await player.setVolume(volume);
      await player.setPlaybackRate(rate);
      await player.play(AssetSource(_asset));
    } on Exception {
      // A silenced device or a busy audio session is not worth an error
      // dialog in a one-tap app.
    }
  }

  void dispose() {
    for (final player in _players) {
      player.dispose();
    }
  }
}
