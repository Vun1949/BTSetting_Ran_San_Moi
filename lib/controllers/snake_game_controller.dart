import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'settings_controller.dart';

enum Direction { up, down, left, right }

@immutable
class Cell {
  final int x;
  final int y;
  const Cell(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cell && runtimeType == other.runtimeType && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);
}

class SnakeGameController extends ChangeNotifier {
  SnakeGameController({
    required SettingsController settings,
    int boardSize = 20,
  })  : _settings = settings,
        _boardSize = boardSize;

  final SettingsController _settings;
  final int _boardSize;
  final Random _rng = Random();

  Timer? _timer;

  List<Cell> _snake = const [];
  List<Cell> get snake => _snake;

  Cell? _food;
  Cell? get food => _food;

  Direction _dir = Direction.right;
  Direction get direction => _dir;

  bool _isRunning = false;
  bool get isRunning => _isRunning;

  bool _isGameOver = false;
  bool get isGameOver => _isGameOver;

  int _score = 0;
  int get score => _score;

  int get boardSize => _boardSize;

  Duration get tick {
    // Dựa vào volume (0..1) để thay đổi tốc độ chút cho vui:
    // volume càng lớn -> chạy nhanh hơn.
    final s = _settings.settings;
    final v = (s?.volume ?? 0.3).clamp(0.0, 1.0);
    final ms = (220 - (v * 120)).round(); // 220..100ms
    return Duration(milliseconds: ms.clamp(80, 240));
  }

  void startNewGame() {
    _timer?.cancel();
    _isRunning = true;
    _isGameOver = false;
    _score = 0;

    final mid = _boardSize ~/ 2;
    _dir = Direction.right;
    _snake = [
      Cell(mid - 2, mid),
      Cell(mid - 1, mid),
      Cell(mid, mid),
    ];
    _spawnFood();
    notifyListeners();

    _timer = Timer.periodic(tick, (_) => _step());
  }

  void pause() {
    if (!_isRunning || _isGameOver) return;
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    notifyListeners();
  }

  void resume() {
    if (_isRunning || _isGameOver) return;
    _isRunning = true;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(tick, (_) => _step());
  }

  void disposeGame() {
    _timer?.cancel();
    _timer = null;
  }

  void changeDirection(Direction next) {
    if (_isGameOver) return;
    if (_isOpposite(_dir, next)) return;
    _dir = next;
    notifyListeners();
  }

  void _step() {
    if (!_isRunning || _isGameOver) return;
    final head = _snake.last;
    final next = _nextCell(head, _dir);

    // wall collision
    if (next.x < 0 || next.y < 0 || next.x >= _boardSize || next.y >= _boardSize) {
      _gameOver();
      return;
    }

    final willEat = (_food != null && next == _food);

    // self collision (allow moving into tail if not growing)
    final bodyToCheck = willEat ? _snake : _snake.sublist(1);
    if (bodyToCheck.contains(next)) {
      _gameOver();
      return;
    }

    final newSnake = List<Cell>.from(_snake);
    newSnake.add(next);
    if (!willEat) {
      newSnake.removeAt(0);
    } else {
      _score += 10;
      _spawnFood(exclude: newSnake.toSet());
    }

    _snake = newSnake;
    notifyListeners();
  }

  void _gameOver() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _isGameOver = true;
    notifyListeners();

    // Lưu điểm theo setting auto-save và cập nhật highscore
    // (settings đã được load ở app khởi động).
    unawaited(_settings.commitScore(_score));
  }

  Cell _nextCell(Cell head, Direction dir) {
    return switch (dir) {
      Direction.up => Cell(head.x, head.y - 1),
      Direction.down => Cell(head.x, head.y + 1),
      Direction.left => Cell(head.x - 1, head.y),
      Direction.right => Cell(head.x + 1, head.y),
    };
  }

  bool _isOpposite(Direction a, Direction b) {
    return (a == Direction.up && b == Direction.down) ||
        (a == Direction.down && b == Direction.up) ||
        (a == Direction.left && b == Direction.right) ||
        (a == Direction.right && b == Direction.left);
  }

  void _spawnFood({Set<Cell>? exclude}) {
    final occupied = exclude ?? _snake.toSet();
    if (occupied.length >= _boardSize * _boardSize) {
      _food = null;
      return;
    }

    while (true) {
      final x = _rng.nextInt(_boardSize);
      final y = _rng.nextInt(_boardSize);
      final c = Cell(x, y);
      if (!occupied.contains(c)) {
        _food = c;
        return;
      }
    }
  }
}

