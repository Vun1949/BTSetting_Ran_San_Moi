class GameSettings {
  final int id;
  final bool soundEnabled;
  final bool autoSaveEnabled;
  final double volume; // 0..1
  final int highScore;
  final int lastScore;

  const GameSettings({
    required this.id,
    required this.soundEnabled,
    required this.autoSaveEnabled,
    required this.volume,
    required this.highScore,
    required this.lastScore,
  });

  factory GameSettings.defaults() {
    return const GameSettings(
      id: 1,
      soundEnabled: true,
      autoSaveEnabled: true,
      volume: 0.3,
      highScore: 0,
      lastScore: 0,
    );
  }

  GameSettings copyWith({
    bool? soundEnabled,
    bool? autoSaveEnabled,
    double? volume,
    int? highScore,
    int? lastScore,
  }) {
    return GameSettings(
      id: id,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
      volume: volume ?? this.volume,
      highScore: highScore ?? this.highScore,
      lastScore: lastScore ?? this.lastScore,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'sound_enabled': soundEnabled ? 1 : 0,
      'autosave_enabled': autoSaveEnabled ? 1 : 0,
      'volume': volume,
      'high_score': highScore,
      'last_score': lastScore,
    };
  }

  static GameSettings fromMap(Map<String, Object?> map) {
    return GameSettings(
      id: (map['id'] as int?) ?? 1,
      soundEnabled: ((map['sound_enabled'] as int?) ?? 1) == 1,
      autoSaveEnabled: ((map['autosave_enabled'] as int?) ?? 1) == 1,
      volume: ((map['volume'] as num?) ?? 0.3).toDouble(),
      highScore: (map['high_score'] as int?) ?? 0,
      lastScore: (map['last_score'] as int?) ?? 0,
    );
  }
}

