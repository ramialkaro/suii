import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything Suii remembers, and the only place it is written.
///
/// There is no account and no server: these four keys in the platform's
/// own preference store are the entire data model. Deleting the app
/// deletes them.
class CelebrationStore extends ChangeNotifier {
  CelebrationStore(this._prefs)
      : _total = _prefs.getInt(_kTotal) ?? 0,
        _bestCombo = _prefs.getInt(_kBestCombo) ?? 0,
        _kitId = _prefs.getString(_kKit) ?? 'home',
        _soundOn = _prefs.getBool(_kSound) ?? true,
        _hapticsOn = _prefs.getBool(_kHaptics) ?? true;

  static const _kTotal = 'suii.total';
  static const _kBestCombo = 'suii.bestCombo';
  static const _kKit = 'suii.kit';
  static const _kSound = 'suii.sound';
  static const _kHaptics = 'suii.haptics';

  static Future<CelebrationStore> load() async =>
      CelebrationStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  int _total;
  int _bestCombo;
  String _kitId;
  bool _soundOn;
  bool _hapticsOn;

  int _combo = 0;

  int get total => _total;
  int get bestCombo => _bestCombo;
  int get combo => _combo;
  String get kitId => _kitId;
  bool get soundOn => _soundOn;
  bool get hapticsOn => _hapticsOn;

  /// Records one celebration and returns the combo it lands on.
  int celebrate() {
    _total += 1;
    _combo += 1;
    if (_combo > _bestCombo) _bestCombo = _combo;
    _prefs
      ..setInt(_kTotal, _total)
      ..setInt(_kBestCombo, _bestCombo);
    notifyListeners();
    return _combo;
  }

  /// Called when the gap between taps grows past the combo window.
  void breakCombo() {
    if (_combo == 0) return;
    _combo = 0;
    notifyListeners();
  }

  void selectKit(String id) {
    if (_kitId == id) return;
    _kitId = id;
    _prefs.setString(_kKit, id);
    notifyListeners();
  }

  void setSound(bool on) {
    _soundOn = on;
    _prefs.setBool(_kSound, on);
    notifyListeners();
  }

  void setHaptics(bool on) {
    _hapticsOn = on;
    _prefs.setBool(_kHaptics, on);
    notifyListeners();
  }

  Future<void> reset() async {
    _total = 0;
    _bestCombo = 0;
    _combo = 0;
    await _prefs.remove(_kTotal);
    await _prefs.remove(_kBestCombo);
    notifyListeners();
  }
}
