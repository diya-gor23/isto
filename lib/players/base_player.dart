import 'piece.dart';
import 'package:flutter/material.dart';

abstract class BasePlayer {
  final String name;
  final Color color; // ✅ MUST be Color here

  List<List<int>> outerPath = [];
  List<List<int>> innerPath = [];
  List<Piece> pieces = [];
  bool killedThisTurn = false;
  bool hasMadeKill = false;
  List<int> homeCoordinate = [];

  BasePlayer({required this.name, required this.color});

  List<int> getPiecePosition(Piece piece) {
    final fullPath = outerPath + innerPath;
    return piece.getCurrentPosition(fullPath);
  }

  void movePiece(int index, int steps, Map<String, BasePlayer> allPlayers);

  void reset() {
    for (var piece in pieces) {
      piece.position = -1;
      piece.hasReachedDestination = false;
    }
    killedThisTurn = false;
    hasMadeKill = false;
  }
}
