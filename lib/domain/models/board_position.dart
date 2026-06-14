class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Position($row, $col)';
}

class Token {
  final int id;
  // -1 = home base, 0-51 = main track, 52-56 = home column, 57 = finished
  final int pathPosition;
  final Position? position;

  const Token({
    required this.id,
    this.pathPosition = -1,
    this.position,
  });

  bool get isHome => pathPosition == -1;
  bool get isFinished => pathPosition >= 57;
  bool get isOnMainTrack => pathPosition >= 0 && pathPosition < 52;
  bool get isInHomeColumn => pathPosition >= 52 && pathPosition < 57;

  Token copyWith({
    int? id,
    int? pathPosition,
    Position? position,
    bool clearPosition = false,
  }) {
    return Token(
      id: id ?? this.id,
      pathPosition: pathPosition ?? this.pathPosition,
      position: clearPosition ? null : (position ?? this.position),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Token &&
          id == other.id &&
          pathPosition == other.pathPosition &&
          position == other.position;

  @override
  int get hashCode => Object.hash(id, pathPosition, position);
}
