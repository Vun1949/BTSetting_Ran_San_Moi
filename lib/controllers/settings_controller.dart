import 'package:flutter/foundation.dart';

import '../data/repositories/settings_repository.dart';
import '../models/game_settings.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({SettingsRepository? repo})
      : _repo = repo ?? SettingsRepository();

  final SettingsRepository _repo;

  GameSettings? _settings;
  GameSettings? get settings => _settings;

  bool get isLoaded => _settings != null;

  Future<void> load() async {
    _settings = await _repo.load();
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    final s = _require();
    _settings = s.copyWith(soundEnabled: value);
    notifyListeners();
    await _repo.save(_settings!);
  }

  Future<void> setAutoSaveEnabled(bool value) async {
    final s = _require();
    _settings = s.copyWith(autoSaveEnabled: value);
    notifyListeners();
    await _repo.save(_settings!);
  }

  Future<void> setVolume(double value) async {
    final s = _require();
    final v = value.clamp(0.0, 1.0);
    _settings = s.copyWith(volume: v);
    notifyListeners();
    await _repo.save(_settings!);
  }

  Future<void> commitScore(int score) async {
    final s = _require();
    final newHigh = score > s.highScore ? score : s.highScore;
    final newLast = s.autoSaveEnabled ? score : s.lastScore;
    _settings = s.copyWith(highScore: newHigh, lastScore: newLast);
    notifyListeners();
    await _repo.save(_settings!);
  }

  Future<void> saveLastScore(int score) async {
    final s = _require();
    if (!s.autoSaveEnabled) return;
    _settings = s.copyWith(lastScore: score);
    notifyListeners();
    await _repo.save(_settings!);
  }

  GameSettings _require() {
    final s = _settings;
    if (s == null) {
      throw StateError('Settings not loaded. Call load() first.');
    }
    return s;
  }
}

