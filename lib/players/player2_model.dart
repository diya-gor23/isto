import 'package:flutter/material.dart';
import 'piece.dart';
import 'base_player.dart';

class Player2 extends BasePlayer {
  Player2({required String name, required Color color})
      : super(name: name, color: color) {
    outerPath = [
      [0, 2], [0, 3], [0, 4], [1, 4], [2, 4], [3, 4], [4, 4],
      [4, 3], [4, 2], [4, 1], [4, 0], [3, 0], [2, 0], [1, 0],
      [0, 0], [0, 1],
    ];

    innerPath = [
      [1, 1], [2, 1], [3, 1], [3, 2],
      [3, 3], [2, 3], [1, 3], [1, 2], [2, 2]
    ];

    pieces = List.generate(4, (i) => Piece(
      playerId: 'P2',
      position: -1,
      homePosition: i,
    ));

    homeCoordinate = [0, 2];
  }

  @override
  void movePiece(int index, int steps, Map<String, BasePlayer> allPlayers) {
    final piece = pieces[index];
    if (piece.hasReachedDestination) return;

    final path = hasMadeKill ? [...outerPath, ...innerPath] : outerPath;
    int start = piece.position == -1 ? 0 : piece.position;
    int newPos = start + steps;

    if (!hasMadeKill && newPos >= outerPath.length) {
      newPos = newPos % outerPath.length;
    }

    if (hasMadeKill && newPos >= path.length) return;

    final target = path[newPos];

    if (_isFinalDestination(target)) {
      piece.hasReachedDestination = true;
      piece.position = -1000;
      return;
    }

    final killed = _findKillablePiece(target, piece.playerId, allPlayers);
    if (killed != null && !_isSafeZone(target)) {
      killed.sendHome();
      killedThisTurn = true;
      hasMadeKill = true;
    }

    piece.position = newPos;
  }

  bool _isFinalDestination(List<int> pos) => pos[0] == 2 && pos[1] == 2;

  Piece? _findKillablePiece(List<int> target, String selfId, Map<String, BasePlayer> allPlayers) {
    for (var player in allPlayers.values) {
      for (var p in player.pieces) {
        if (p.playerId == selfId || p.position == -1 || p.hasReachedDestination) continue;
        final path = player.hasMadeKill
            ? [...player.outerPath, ...player.innerPath]
            : player.outerPath;
        final pos = p.getCurrentPosition(path);
        if (pos[0] == target[0] && pos[1] == target[1]) return p;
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
