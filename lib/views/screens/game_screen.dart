import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/settings_controller.dart';
import '../../controllers/snake_game_controller.dart';
import '../widgets/snake_board.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Offset? _dragStart;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SnakeGameController>().startNewGame();
    });
  }

  @override
  void dispose() {
    context.read<SnakeGameController>().disposeGame();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<SnakeGameController>();
    final settings = context.watch<SettingsController>().settings;
    final soundEnabled = settings?.soundEnabled ?? true;

    final boardPx = min(MediaQuery.sizeOf(context).width, 520.0) - 32;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rắn săn mồi'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              size: 20,
              color: const Color(0xFF0F766E),
            ),
          ),
          IconButton(
            tooltip: game.isRunning ? 'Tạm dừng' : 'Tiếp tục',
            onPressed: game.isGameOver
                ? null
                : () => game.isRunning ? game.pause() : game.resume(),
            icon: Icon(game.isRunning ? Icons.pause : Icons.play_arrow),
          ),
          IconButton(
            tooltip: 'Chơi lại',
            onPressed: () => game.startNewGame(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6F7FB), Color(0xFFEFF7F6)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F766E).withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.sports_esports_rounded, color: Color(0xFF0F766E)),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Điểm', style: TextStyle(color: Color(0xFF52607A), fontWeight: FontWeight.w700)),
                                  Text(
                                    '${game.score}',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: (game.isGameOver ? const Color(0xFFE11D48) : const Color(0xFF0F766E))
                                  .withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              game.isGameOver ? 'GAME OVER' : (game.isRunning ? 'ĐANG CHƠI' : 'TẠM DỪNG'),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: game.isGameOver ? const Color(0xFFE11D48) : const Color(0xFF0F766E),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (d) => _dragStart = d.localPosition,
                    onPanEnd: (_) => _dragStart = null,
                    onPanUpdate: (d) {
                      final start = _dragStart;
                      if (start == null) return;
                      final delta = d.localPosition - start;
                      if (delta.distance < 18) return;

                      if (delta.dx.abs() > delta.dy.abs()) {
                        game.changeDirection(delta.dx > 0 ? Direction.right : Direction.left);
                      } else {
                        game.changeDirection(delta.dy > 0 ? Direction.down : Direction.up);
                      }
                      _dragStart = null;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE6E8F0)),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0B1220).withValues(alpha: 0.06),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: SnakeBoard(
                        size: boardPx,
                        boardSize: game.boardSize,
                        snake: game.snake,
                        food: game.food,
                        direction: game.direction,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Vuốt màn hình để đổi hướng (lên/xuống/trái/phải)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF52607A), fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  if (game.isGameOver)
                    FilledButton.icon(
                      onPressed: () => game.startNewGame(),
                      icon: const Icon(Icons.replay),
                      label: const Text('Chơi lại'),
                    )
                  else if (!game.isRunning)
                    FilledButton.icon(
                      onPressed: () => game.resume(),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Tiếp tục'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

