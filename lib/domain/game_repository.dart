import 'models/player.dart';
import 'models/board_position.dart';

abstract class GameRepository {
  List<Player> initializePlayers(int playerCount);
  int rollDice();
  List<Token> getValidTokens(Player player, int diceValue);
  Player moveToken(Player player, Token token, int diceValue);
  Player handleCollision(Player targetPlayer, Position capturePos, List<Player> allPlayers);
  bool checkWinner(Player player);
}
