import 'package:flutter/material.dart';

import '../../controllers/snake_game_controller.dart';

class SnakeBoard extends StatelessWidget {
  const SnakeBoard({
    super.key,
    required this.size,
    required this.boardSize,
    required this.snake,
    required this.food,
    required this.direction,
  });

  final double size;
  final int boardSize;
  final List<Cell> snake;
  final Cell? food;
  final Direction direction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SnakePainter(
          boardSize: boardSize,
          snake: snake,
          food: food,
          direction: direction,
          theme: Theme.of(context),
        ),
      ),
    );
  }
}

class _SnakePainter extends CustomPainter {
  _SnakePainter({
    required this.boardSize,
    required this.snake,
    required this.food,
    required this.direction,
    required this.theme,
  });

  final int boardSize;
  final List<Cell> snake;
  final Cell? food;
  final Direction direction;
  final ThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / boardSize;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFF1F7F6)],
      ).createShader(Offset.zero & size);
    final gridPaint = Paint()
      ..color = theme.dividerColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawRect(Offset.zero & size, bgPaint);

    // grid
    for (var i = 0; i <= boardSize; i++) {
      final d = i * cell;
      canvas.drawLine(Offset(d, 0), Offset(d, size.height), gridPaint);
      canvas.drawLine(Offset(0, d), Offset(size.width, d), gridPaint);
    }

    // food (quả táo)
    if (food != null) {
      final fx = food!.x * cell;
      final fy = food!.y * cell;
      final center = Offset(fx + cell / 2, fy + cell / 2);
      final radius = cell * 0.30;

      final applePaint = Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFE11D48)],
          stops: [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, applePaint);

      // highlight
      final hlPaint = Paint()..color = Colors.white.withValues(alpha: 0.22);
      canvas.drawCircle(center.translate(-radius * 0.25, -radius * 0.25), radius * 0.35, hlPaint);

      // stem
      final stemPaint = Paint()
        ..color = const Color(0xFF6B3F2A)
        ..strokeWidth = cell * 0.08
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        center.translate(0, -radius * 0.9),
        center.translate(radius * 0.05, -radius * 1.25),
        stemPaint,
      );

      // leaf
      final leafPaint = Paint()..color = const Color(0xFF16A34A);
      final leafPath = Path()
        ..moveTo(center.dx + radius * 0.05, center.dy - radius * 1.20)
        ..quadraticBezierTo(
          center.dx + radius * 0.65,
          center.dy - radius * 1.28,
          center.dx + radius * 0.42,
          center.dy - radius * 0.80,
        )
        ..quadraticBezierTo(
          center.dx + radius * 0.10,
          center.dy - radius * 0.92,
          center.dx + radius * 0.05,
          center.dy - radius * 1.20,
        )
        ..close();
      canvas.drawPath(leafPath, leafPaint);
    }

    if (snake.isEmpty) return;

    // snake (vẽ "giống rắn" hơn: thân bo tròn + gradient, đầu có mắt)
    final head = snake.last;
    final snakeBounds = Offset.zero & size;
    final bodyShader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF10B981), Color(0xFF0F766E)],
    ).createShader(snakeBounds);
    final bodyPaint = Paint()..shader = bodyShader;

    for (var i = 0; i < snake.length; i++) {
      final c = snake[i];
      final x = c.x * cell;
      final y = c.y * cell;
      final isHead = i == snake.length - 1;
      final t = i / (snake.length - 1).clamp(1, 999);

      final inflate = isHead ? cell * 0.04 : cell * (0.10 + (0.06 * (1 - t)));
      final rect = Rect.fromLTWH(x, y, cell, cell).deflate(inflate);
      final radius = isHead ? cell * 0.38 : cell * 0.30;

      // shadow-ish
      final shadow = Paint()..color = const Color(0xFF0B1220).withValues(alpha: 0.08);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.translate(0, cell * 0.02), Radius.circular(radius)),
        shadow,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), bodyPaint);
    }

    // eyes on head
    final hx = head.x * cell;
    final hy = head.y * cell;
    final headRect = Rect.fromLTWH(hx, hy, cell, cell).deflate(cell * 0.10);
    final headCenter = headRect.center;

    Offset eye1;
    Offset eye2;
    switch (direction) {
      case Direction.right:
        eye1 = headCenter.translate(cell * 0.14, -cell * 0.10);
        eye2 = headCenter.translate(cell * 0.14, cell * 0.10);
        break;
      case Direction.left:
        eye1 = headCenter.translate(-cell * 0.14, -cell * 0.10);
        eye2 = headCenter.translate(-cell * 0.14, cell * 0.10);
        break;
      case Direction.up:
        eye1 = headCenter.translate(-cell * 0.10, -cell * 0.14);
        eye2 = headCenter.translate(cell * 0.10, -cell * 0.14);
        break;
      case Direction.down:
        eye1 = headCenter.translate(-cell * 0.10, cell * 0.14);
        eye2 = headCenter.translate(cell * 0.10, cell * 0.14);
        break;
    }

    final eyeWhite = Paint()..color = Colors.white.withValues(alpha: 0.95);
    final pupil = Paint()..color = const Color(0xFF0B1220).withValues(alpha: 0.85);
    final eyeR = cell * 0.085;
    final pupilR = cell * 0.040;
    canvas.drawCircle(eye1, eyeR, eyeWhite);
    canvas.drawCircle(eye2, eyeR, eyeWhite);
    canvas.drawCircle(eye1, pupilR, pupil);
    canvas.drawCircle(eye2, pupilR, pupil);
  }

  @override
  bool shouldRepaint(covariant _SnakePainter oldDelegate) {
    return oldDelegate.snake != snake ||
        oldDelegate.food != food ||
        oldDelegate.boardSize != boardSize ||
        oldDelegate.direction != direction;
  }
}

