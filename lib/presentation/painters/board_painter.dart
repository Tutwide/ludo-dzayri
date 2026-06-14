import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ludo_game/domain/models/player.dart';
import 'package:ludo_game/domain/models/board_position.dart';

class BoardPainter extends CustomPainter {
  final List<Player> players;
  final List<Token> validTokens;
  final int currentPlayerIndex;

  BoardPainter({
    required this.players,
    required this.validTokens,
    required this.currentPlayerIndex,
  });

  static const _red    = Color(0xFFE53935);
  static const _green  = Color(0xFF43A047);
  static const _yellow = Color(0xFFFDD835);
  static const _blue   = Color(0xFF1E88E5);
  static const _playerColors = [_red, _green, _yellow, _blue];

  static const _safeIndices = {0, 8, 13, 21, 26, 34, 39, 47};

  static const _mainTrack = [
    Position(6,1),Position(6,2),Position(6,3),Position(6,4),Position(6,5),
    Position(5,6),Position(4,6),Position(3,6),Position(2,6),Position(1,6),
    Position(0,6),Position(0,7),Position(0,8),
    Position(1,8),Position(2,8),Position(3,8),Position(4,8),Position(5,8),
    Position(6,9),Position(6,10),Position(6,11),Position(6,12),Position(6,13),Position(6,14),
    Position(7,14),Position(8,14),
    Position(8,13),Position(8,12),Position(8,11),Position(8,10),Position(8,9),
    Position(9,8),Position(10,8),Position(11,8),Position(12,8),Position(13,8),
    Position(14,8),Position(14,7),Position(14,6),
    Position(13,6),Position(12,6),Position(11,6),Position(10,6),Position(9,6),
    Position(8,5),Position(8,4),Position(8,3),Position(8,2),Position(8,1),
    Position(8,0),Position(7,0),Position(6,0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / 15;
    _drawBg(canvas, size);
    _drawHomeAreas(canvas, c);
    _drawCross(canvas, c);
    _drawHomeColumns(canvas, c);
    _drawCenter(canvas, c);
    _drawStars(canvas, c);
    _drawTokens(canvas, c);
    _drawGrid(canvas, size, c);
  }

  void _drawBg(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFFCFAF0),
    );
  }

  void _drawHomeAreas(Canvas canvas, double c) {
    final areas = [
      [Rect.fromLTWH(0, 0, c*6, c*6), _red],
      [Rect.fromLTWH(c*9, 0, c*6, c*6), _green],
      [Rect.fromLTWH(c*9, c*9, c*6, c*6), _yellow],
      [Rect.fromLTWH(0, c*9, c*6, c*6), _blue],
    ];

    final homeTokenSpots = [
      [Position(1,1), Position(1,3), Position(3,1), Position(3,3)],
      [Position(1,11), Position(1,13), Position(3,11), Position(3,13)],
      [Position(11,11), Position(11,13), Position(13,11), Position(13,13)],
      [Position(11,1), Position(11,3), Position(13,1), Position(13,3)],
    ];

    for (int i = 0; i < 4; i++) {
      final rect = areas[i][0] as Rect;
      final color = areas[i][1] as Color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(c * 0.5)),
        Paint()..color = color,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(c * 0.4), Radius.circular(c * 0.35)),
        Paint()..color = Colors.white.withOpacity(0.92),
      );
      for (final pos in homeTokenSpots[i]) {
        final ctr = Offset((pos.col + 0.5) * c, (pos.row + 0.5) * c);
        canvas.drawCircle(ctr, c * 0.33, Paint()..color = color.withOpacity(0.3));
        canvas.drawCircle(ctr, c * 0.28, Paint()..color = color.withOpacity(0.15));
      }
    }
  }

  void _drawCross(Canvas canvas, double c) {
    final paint = Paint()..color = Colors.white;
    for (int row = 0; row < 15; row++) {
      for (int col = 0; col < 15; col++) {
        if ((row >= 6 && row <= 8) || (col >= 6 && col <= 8)) {
          canvas.drawRect(Rect.fromLTWH(col * c, row * c, c, c), paint);
        }
      }
    }
  }

  void _drawHomeColumns(Canvas canvas, double c) {
    final strips = [
      [[Position(7,1),Position(7,2),Position(7,3),Position(7,4),Position(7,5)], _red],
      [[Position(1,7),Position(2,7),Position(3,7),Position(4,7),Position(5,7)], _green],
      [[Position(7,9),Position(7,10),Position(7,11),Position(7,12),Position(7,13)], _yellow],
      [[Position(9,7),Position(10,7),Position(11,7),Position(12,7),Position(13,7)], _blue],
    ];
    for (final strip in strips) {
      final cells = strip[0] as List<Position>;
      final color = strip[1] as Color;
      for (final pos in cells) {
        canvas.drawRect(
          Rect.fromLTWH(pos.col * c, pos.row * c, c, c),
          Paint()..color = color.withOpacity(0.75),
        );
      }
    }
  }

  void _drawCenter(Canvas canvas, double c) {
    final cx = 7.5 * c;
    final cy = 7.5 * c;
    final colors = [_red, _green, _yellow, _blue];
    final triangles = [
      [Offset(6*c,6*c), Offset(9*c,6*c), Offset(cx,cy)],
      [Offset(9*c,6*c), Offset(9*c,9*c), Offset(cx,cy)],
      [Offset(9*c,9*c), Offset(6*c,9*c), Offset(cx,cy)],
      [Offset(6*c,9*c), Offset(6*c,6*c), Offset(cx,cy)],
    ];
    for (int i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(triangles[i][0].dx, triangles[i][0].dy)
        ..lineTo(triangles[i][1].dx, triangles[i][1].dy)
        ..lineTo(triangles[i][2].dx, triangles[i][2].dy)
        ..close();
      canvas.drawPath(path, Paint()..color = colors[i]);
    }
    _star(canvas, Offset(cx, cy), c * 0.45, Colors.white.withOpacity(0.95));
  }

  void _drawStars(Canvas canvas, double c) {
    for (final idx in _safeIndices) {
      final pos = _mainTrack[idx];
      _star(canvas, Offset((pos.col + 0.5) * c, (pos.row + 0.5) * c),
          c * 0.32, Colors.amber.withOpacity(0.85));
    }
  }

  void _star(Canvas canvas, Offset center, double r, Color color) {
    const pts = 5;
    final path = Path();
    for (int i = 0; i < pts * 2; i++) {
      final rad = i.isEven ? r : r * 0.4;
      final angle = (i * math.pi / pts) - math.pi / 2;
      final x = center.dx + rad * math.cos(angle);
      final y = center.dy + rad * math.sin(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawGrid(Canvas canvas, Size size, double c) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    for (int i = 0; i <= 15; i++) {
      canvas.drawLine(Offset(i * c, 0), Offset(i * c, size.height), paint);
      canvas.drawLine(Offset(0, i * c), Offset(size.width, i * c), paint);
    }
  }

  void _drawTokens(Canvas canvas, double c) {
    final validSet = validTokens.toSet();
    for (int pi = 0; pi < players.length; pi++) {
      final color = _playerColors[pi];
      for (final token in players[pi].tokens) {
        if (token.isFinished || token.position == null) continue;
        final pos = token.position!;
        final center = Offset((pos.col + 0.5) * c, (pos.row + 0.5) * c);
        final r = c * 0.38;
        final isValid = validSet.contains(token);
        _drawToken(canvas, center, r, color, isValid);
      }
    }
  }

  void _drawToken(Canvas canvas, Offset center, double r, Color color, bool isValid) {
    if (isValid) {
      canvas.drawCircle(
        center, r * 1.45,
        Paint()
          ..color = Colors.yellow.withOpacity(0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(center, r * 1.35,
          Paint()
            ..color = Colors.yellow
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
    }
    canvas.drawCircle(center.translate(2, 3), r,
        Paint()..color = Colors.black.withOpacity(0.22));
    canvas.drawCircle(center, r, Paint()..color = Colors.white);
    canvas.drawCircle(center, r * 0.82, Paint()..color = color);
    canvas.drawCircle(center, r * 0.45,
        Paint()..color = Colors.white.withOpacity(0.55));
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.players != players ||
      old.validTokens != validTokens ||
      old.currentPlayerIndex != currentPlayerIndex;
}
