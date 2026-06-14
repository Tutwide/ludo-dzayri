import 'dart:math';
import 'package:ludo_game/domain/game_repository.dart';
import 'package:ludo_game/domain/models/board_position.dart';
import 'package:ludo_game/domain/models/player.dart';

class GameRepositoryImpl implements GameRepository {
  static const _entryPoints = [0, 13, 26, 39];

  static const _mainTrack = [
    Position(6, 1),  Position(6, 2),  Position(6, 3),  Position(6, 4),  Position(6, 5),
    Position(5, 6),  Position(4, 6),  Position(3, 6),  Position(2, 6),  Position(1, 6),
    Position(0, 6),  Position(0, 7),  Position(0, 8),
    Position(1, 8),  Position(2, 8),  Position(3, 8),  Position(4, 8),  Position(5, 8),
    Position(6, 9),  Position(6, 10), Position(6, 11), Position(6, 12), Position(6, 13), Position(6, 14),
    Position(7, 14), Position(8, 14),
    Position(8, 13), Position(8, 12), Position(8, 11), Position(8, 10), Position(8, 9),
    Position(9, 8),  Position(10, 8), Position(11, 8), Position(12, 8), Position(13, 8),
    Position(14, 8), Position(14, 7), Position(14, 6),
    Position(13, 6), Position(12, 6), Position(11, 6), Position(10, 6), Position(9, 6),
    Position(8, 5),  Position(8, 4),  Position(8, 3),  Position(8, 2),  Position(8, 1),
    Position(8, 0),  Position(7, 0),  Position(6, 0),
  ];

  static const _safeSquares = {0, 8, 13, 21, 26, 34, 39, 47};

  static const _homeColumns = [
    [Position(7,1), Position(7,2), Position(7,3), Position(7,4), Position(7,5)],
    [Position(1,7), Position(2,7), Position(3,7), Position(4,7), Position(5,7)],
    [Position(7,13), Position(7,12), Position(7,11), Position(7,10), Position(7,9)],
    [Position(13,7), Position(12,7), Position(11,7), Position(10,7), Position(9,7)],
  ];

  static const _homeBasePositions = [
    [Position(1,1), Position(1,3), Position(3,1), Position(3,3)],
    [Position(1,11), Position(1,13), Position(3,11), Position(3,13)],
    [Position(11,11), Position(11,13), Position(13,11), Position(13,13)],
    [Position(11,1), Position(11,3), Position(13,1), Position(13,3)],
  ];

  final _rng = Random();

  @override
  int rollDice() => _rng.nextInt(6) + 1;

  @override
  List<Player> initializePlayers(int playerCount) {
    final names = ['Player 1', 'Player 2', 'Player 3', 'Player 4'];
    return List.generate(playerCount, (i) => Player(
      id: i,
      name: names[i],
      tokens: List.generate(4, (j) => Token(
        id: j,
        pathPosition: -1,
        position: _homeBasePositions[i][j],
      )),
    ));
  }

  @override
  List<Token> getValidTokens(Player player, int diceValue) {
    return player.tokens.where((token) {
      if (token.isFinished) return false;
      if (token.isHome) return diceValue == 6;
      final newPos = token.pathPosition + diceValue;
      return newPos <= 57;
    }).toList();
  }

  @override
  Player moveToken(Player player, Token token, int diceValue) {
    if (token.isFinished) return player;

    int newPathPos;
    Position? newGridPos;

    if (token.isHome) {
      if (diceValue != 6) return player;
      newPathPos = 0;
      newGridPos = _gridPos(player.id, 0);
    } else {
      newPathPos = token.pathPosition + diceValue;
      if (newPathPos > 57) return player;
      newGridPos = newPathPos >= 57 ? null : _gridPos(player.id, newPathPos);
    }

    final updatedToken = Token(
      id: token.id,
      pathPosition: newPathPos,
      position: newGridPos,
    );

    final updatedTokens = List<Token>.from(player.tokens);
    updatedTokens[token.id] = updatedToken;
    return player.copyWith(tokens: updatedTokens);
  }

  @override
  Player handleCollision(Player targetPlayer, Position capturePos, List<Player> allPlayers) {
    int? absIdx;
    for (int i = 0; i < _mainTrack.length; i++) {
      if (_mainTrack[i] == capturePos) {
        absIdx = i;
        break;
      }
    }

    if (absIdx == null) return targetPlayer;
    if (_safeSquares.contains(absIdx)) return targetPlayer;

    final tokensAtPos = targetPlayer.tokens
        .where((t) => !t.isHome && !t.isFinished && t.position == capturePos)
        .length;
    if (tokensAtPos >= 2) return targetPlayer;

    bool captured = false;
    final updatedTokens = List<Token>.from(targetPlayer.tokens);
    for (int i = 0; i < updatedTokens.length; i++) {
      final t = updatedTokens[i];
      if (!t.isHome && !t.isFinished && t.position == capturePos) {
        updatedTokens[i] = Token(
          id: t.id,
          pathPosition: -1,
          position: _homeBasePositions[targetPlayer.id][t.id],
        );
        captured = true;
      }
    }

    return captured ? targetPlayer.copyWith(tokens: updatedTokens) : targetPlayer;
  }

  @override
  bool checkWinner(Player player) => player.tokens.every((t) => t.isFinished);

  Position? _gridPos(int playerIndex, int pathPos) {
    if (pathPos < 0 || pathPos >= 57) return null;
    if (pathPos < 52) {
      final absIdx = (_entryPoints[playerIndex] + pathPos) % 52;
      return _mainTrack[absIdx];
    }
    final homeIdx = pathPos - 52;
    return _homeColumns[playerIndex][homeIdx];
  }
}
