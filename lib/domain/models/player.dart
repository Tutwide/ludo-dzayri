import 'board_position.dart';

class Player {
  final int id;
  final String name;
  final List<Token> tokens;

  const Player({
    required this.id,
    required this.name,
    required this.tokens,
  });

  Player copyWith({int? id, String? name, List<Token>? tokens}) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      tokens: tokens ?? this.tokens,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player && id == other.id && tokens == other.tokens;

  @override
  int get hashCode => Object.hash(id, tokens);
}
