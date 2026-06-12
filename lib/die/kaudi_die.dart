import 'dart:math';

class KaudiDie {
  final Random _random = Random();

  /// Rolls 4 kaudis and returns the result: 1, 2, 3, 4, or 8
  int roll() {
    List<int> kaudis = List.generate(4, (_) => _random.nextBool() ? 1 : 0);
    int openCount = kaudis.reduce((a, b) => a + b);

    return openCount == 0 ? 8 : openCount;
  }

  /// Checks if the player gets another turn
  bool isBonusTurn(int value) {
    return value == 4 || value == 8;
  }
}
