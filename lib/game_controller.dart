import 'players/player1_model.dart';
import 'players/player2_model.dart';
import 'players/player3_model.dart';
import 'players/player4_model.dart';
import 'players/base_player.dart';
import 'players/piece.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class GameController {
  int currentPlayer = 1;
  int? lastRoll;
  bool canMove = false;

  int? pendingDecisionPieceIndex;
  String? pendingDecisionPlayerId;
  List<List<int>> decisionOptions = [];

  final Map<String, BasePlayer> allPlayersMap = {};
  final List<BasePlayer> players = [];

  // Constructor using dynamic player data
  GameController.fromPlayerData(List<Map<String, String>> data) {
    int id = 1;
    for (var player in data) {
      final name = player["name"]!;
      final colorName = player["color"]!;
      final color = _getColorFromName(colorName); // This returns a Color
      final playerId = 'P$id';

      late BasePlayer newPlayer;
      switch (id) {
        case 1:
          newPlayer = Player1(name: name, color: color);
          break;
        case 2:
          newPlayer = Player2(name: name, color: color);
          break;
        case 3:
          newPlayer = Player3(name: name, color: color);
          break;
        case 4:
          newPlayer = Player4(name: name, color: color);
          break;
        default:
          continue;
      }

      players.add(newPlayer);
      allPlayersMap[playerId] = newPlayer;
      id++;
    }
  }

  BasePlayer get activePlayer => players[currentPlayer - 1];

  Color get currentPlayerColor {
    return activePlayer.color;
  }

  String get currentPlayerName => activePlayer.name;

  void reset() {
    for (final p in allPlayersMap.values) {
      p.reset();
    }
    currentPlayer = 1;
    lastRoll = null;
    canMove = false;
    pendingDecisionPieceIndex = null;
    pendingDecisionPlayerId = null;
    decisionOptions.clear();
  }

  void rollKaudi() {
    final roll = _rollKaudi();
    lastRoll = roll;
    canMove = true;

    final movable = getMovablePieceIndexes();
    if (movable.isEmpty) {
      if (!shouldGetAnotherTurn()) {
        endTurn();
      }
      lastRoll = null;
    }
  }

  bool tryMovePiece(int index) {
    if (lastRoll == null || !canMove) return false;

    final piece = activePlayer.pieces[index];
    final hadKilledBefore = activePlayer.killedThisTurn;

    activePlayer.movePiece(index, lastRoll!, allPlayersMap);
    canMove = false;

    if (piece.position == -500) {
      if (activePlayer.hasMadeKill) {
        _setDecision(index, activePlayer.outerPath[0], activePlayer.innerPath[0]);
      } else {
        piece.position = 0;
      }
      return true;
    }

    if (piece.position == -999) {
      if (piece.hasUsedInnerLoop) {
        piece.hasReachedDestination = true;
        piece.position = -1;
      } else {
        _setDecision(index, activePlayer.innerPath[0], [2, 2]);
        return true;
      }
    }

    if (shouldGetAnotherTurn(hadKilledBefore)) {
      lastRoll = null;
    } else {
      endTurn();
    }

    return true;
  }

  bool tryHandleDecision(int row, int col) {
    if (pendingDecisionPieceIndex == null || pendingDecisionPlayerId == null) return false;

    final player = allPlayersMap[pendingDecisionPlayerId!]!;
    final piece = player.pieces[pendingDecisionPieceIndex!];

    if (row == 2 && col == 2) {
      piece.hasReachedDestination = true;
      piece.position = -1;
    } else if (_matchCoord(player.outerPath[0], row, col)) {
      piece.position = 0;
    } else if (_matchCoord(player.innerPath[0], row, col)) {
      piece.position = player.outerPath.length;
      piece.hasUsedInnerLoop = true;
    }

    pendingDecisionPieceIndex = null;
    pendingDecisionPlayerId = null;
    decisionOptions.clear();

    if (!shouldGetAnotherTurn()) {
      endTurn();
    } else {
      lastRoll = null;
    }

    return true;
  }

  List<int> _rollOptions = [1, 2, 3, 4, 8];
  int _rollKaudi() {
    _rollOptions.shuffle();
    return _rollOptions.first;
  }

  List<int> getMovablePieceIndexes() {
    if (lastRoll == null) return [];

    final list = <int>[];
    for (int i = 0; i < activePlayer.pieces.length; i++) {
      final p = activePlayer.pieces[i];
      if (_canPieceMove(p)) list.add(i);
    }
    return list;
  }

  bool _canPieceMove(Piece piece) {
    if (piece.hasReachedDestination) return false;
    if (piece.position == -1) return true;

    final path = activePlayer.hasMadeKill
        ? [...activePlayer.outerPath, ...activePlayer.innerPath]
        : activePlayer.outerPath;

    return (piece.position + lastRoll!) < path.length;
  }

  void _endTurn() {
    activePlayer.killedThisTurn = false;
    lastRoll = null;
    canMove = false;
    currentPlayer = (currentPlayer % players.length) + 1;
  }

  bool _shouldGetAnotherTurn([bool hadKilledBefore = false]) {
    if (lastRoll == 4 || lastRoll == 8) return true;
    if (activePlayer.killedThisTurn && !hadKilledBefore) return true;
    return false;
  }

  void _setDecision(int pieceIndex, List<int> opt1, List<int> opt2) {
    pendingDecisionPieceIndex = pieceIndex;
    pendingDecisionPlayerId = activePlayer.pieces[pieceIndex].playerId;
    decisionOptions = [opt1, opt2];
  }

  bool _matchCoord(List<int> coord, int r, int c) => coord[0] == r && coord[1] == c;

  List<List<int>> getPendingDecisionPositions() => decisionOptions;

  String? getWinnerName() {
    for (final entry in allPlayersMap.entries) {
      if (entry.value.pieces.every((p) => p.hasReachedDestination)) {
        return entry.value.name;
      }
    }
    return null;
  }

  Color _getColorFromName(String name) {
    switch (name.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'blue':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  // ✅ Public versions for UI (GameScreen) to call
  void endTurn() => _endTurn();
  bool shouldGetAnotherTurn([bool hadKilledBefore = false]) => _shouldGetAnotherTurn(hadKilledBefore);
}
