class Piece {
  final String playerId;
  int position;
  final int homePosition;
  bool hasReachedDestination = false;

  /// ✅ New field to track if inner loop was already taken
  bool hasUsedInnerLoop = false;

  Piece({
    required this.playerId,
    required this.position,
    required this.homePosition,
  });

  void sendHome() {
    position = -1;
    hasReachedDestination = false;
    hasUsedInnerLoop = false; // ✅ Reset inner loop state on kill
  }

  /// Returns the [row, col] coordinates of the piece on the board.
  /// Returns [-1, -1] if the piece is at home or invalid position.
  List<int> getCurrentPosition(List<List<int>> path) {
    if (position < 0 || position >= path.length) return [-1, -1];
    return path[position];
  }
}
