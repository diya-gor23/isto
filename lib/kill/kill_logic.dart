class Piece {
  String playerId;
  int position;
  final int homePosition;

  Piece({
    required this.playerId,
    required this.position,
    required this.homePosition,
  });

  void sendHome() {
    position = homePosition;
  }
}

class KillLogic {
  /// Checks for kill and sends the killed piece back to its home
  List<Piece> checkAndApplyKill(List<Piece> pieces, Piece currentMove) {
    for (var other in pieces) {
      if (other.position == currentMove.position &&
          other.playerId != currentMove.playerId) {
        // Kill happens
        other.sendHome();
      }
    }
    return pieces;
  }
}
