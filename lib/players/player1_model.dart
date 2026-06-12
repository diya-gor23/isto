import 'package:flutter/material.dart';
import 'piece.dart';
import 'base_player.dart';

class Player1 extends BasePlayer {
  Player1({required String name, required Color color}): super(name: name, color: color) {
    outerPath = [
      [2, 0], [1, 0], [0, 0], [0, 1], [0, 2], [0, 3], [0, 4],
      [1, 4], [2, 4], [3, 4], [4, 4], [4, 3], [4, 2], [4, 1],
      [4, 0], [3, 0],
    ];

    innerPath = [
      [3, 1], [3, 2], [3, 3], [2, 3], [1, 3], [1, 2],
      [1, 1], [2, 1], [2, 2],
    ];

    pieces = List.generate(4, (i) => Piece(
      playerId: 'P1',
      position: -1,
      homePosition: i,
    ));

    homeCoordinate = [2, 0];
  }

  @override
  void movePiece(int index, int steps, Map<String, BasePlayer> allPlayers) {
    final piece = pieces[index];
    if (piece.hasReachedDestination) return;

    final outerLen = outerPath.length;
    final fullPath = [...outerPath, ...innerPath];

    // Determine starting position
    int start = piece.position == -1 ? 0 : piece.position;
    int newPos = start + steps;

    List<int> targetPos;

    if (!hasMadeKill) {
      // Still in outer loop only
      targetPos = outerPath[newPos % outerLen];
    } else {
      // Transitioned to full path after a kill
      if (newPos >= fullPath.length) return; // Prevent out-of-bounds
      targetPos = fullPath[newPos];
    }

    // ☠️ KILL Logic
    Piece? killed = _findKillablePiece(targetPos, piece.playerId, allPlayers);
    if (killed != null && !_isSafeZone(targetPos)) {
      killed.sendHome();
      killedThisTurn = true;
      hasMadeKill = true;

      // Recalculate position in full path
      final adjustedIndex = fullPath.indexWhere(
            (coord) => coord[0] == targetPos[0] && coord[1] == targetPos[1],
      );
      if (adjustedIndex != -1) {
        piece.position = adjustedIndex;
      }
      return;
    }

    // 🏁 Final destination check
    if (hasMadeKill && _isFinalDestination(targetPos)) {
      piece.hasReachedDestination = true;
      piece.position = -1000;
      return;
    }


    // ✅ Normal Move
    piece.position = newPos;
  }

  bool _isFinalDestination(List<int> pos) => pos[0] == 2 && pos[1] == 2;

  Piece? _findKillablePiece(List<int> targetPos, String selfId, Map<String, BasePlayer> allPlayers) {
    for (var player in allPlayers.values) {
      for (var p in player.pieces) {
        if (p.playerId == selfId || p.position == -1 || p.hasReachedDestination) continue;

        final path = player.hasMadeKill
            ? [...player.outerPath, ...player.innerPath]
            : player.outerPath;

        final pos = p.getCurrentPosition(path);
        if (pos[0] == targetPos[0] && pos[1] == targetPos[1]) return p;
      }
    }
    return null;
  }

  bool _isSafeZone(List<int> pos) {
    return const [
      [2, 0], [0, 2], [2, 4], [4, 2], [2, 2]
    ].any((safe) => safe[0] == pos[0] && safe[1] == pos[1]);
  }
}
