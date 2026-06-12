import 'package:flutter/material.dart';
import 'game_controller.dart';
import 'board/board_widget.dart';
import 'board/kaudi_roll_widgets.dart'; // Adjust path if needed


class GameScreen extends StatefulWidget {
  final List<Map<String, String>> playerData;

  const GameScreen({super.key, required this.playerData});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController controller;

  @override
  void initState() {
    super.initState();
    controller = GameController.fromPlayerData(widget.playerData);
  }


  void onPieceTap(int index) {
    if (controller.tryMovePiece(index)) {
      setState(() {});
      checkWinner();
    }
  }

  void onCellTap(int row, int col) {
    if (controller.tryHandleDecision(row, col)) {
      setState(() {});
      checkWinner();
    }
  }

  void onRollKaudi() {
    setState(() => controller.rollKaudi());
  }

  void checkWinner() {
    final winner = controller.getWinnerName();
    if (winner != null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("🎉 Game Over! 🎉"),
          content: Text("Player $winner has won the game!"),
          actions: [
            TextButton(
              child: const Text("New Game"),
              onPressed: () {
                Navigator.of(context).pop();
                setState(() => controller.reset());
              },
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ISTO - ${controller.currentPlayerName}'s Turn"),
        backgroundColor: controller.currentPlayerColor,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: GameBoard(
              controller: controller,
              onPieceTap: onPieceTap,
              onCellTap: onCellTap,
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: controller.currentPlayerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: controller.currentPlayerColor, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${controller.currentPlayerName}'s Turn",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: controller.currentPlayerColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  KaudiRollWidget(
                    isDisabled: controller.lastRoll != null,
                    onRollComplete: (value) {
                      setState(() {
                        controller.lastRoll = value;
                        controller.canMove = true;
                        if (controller.getMovablePieceIndexes().isEmpty) {
                          if (!controller.shouldGetAnotherTurn()) {
                            controller.endTurn();
                          }
                          controller.lastRoll = null;
                        }
                      });
                    },
                  ),


                  const SizedBox(height: 15),
                  if (controller.pendingDecisionPieceIndex != null)
                    const Text(
                      "Tap a highlighted cell to continue",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),

                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
