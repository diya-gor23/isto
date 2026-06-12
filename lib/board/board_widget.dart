import 'package:flutter/material.dart';
import '../game_controller.dart';
import '../players/piece.dart';

class GameBoard extends StatelessWidget {
  final GameController controller;
  final Function(int) onPieceTap;
  final Function(int row, int col)? onCellTap;
  final double cellSize;

  const GameBoard({
    super.key,
    required this.controller,
    required this.onPieceTap,
    this.onCellTap,
    this.cellSize = 60.0,
  });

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

  Decoration _getCellDecoration(int row, int col) {
    bool isTarget = controller.getPendingDecisionPositions().any((p) => p[0] == row && p[1] == col);

    if ((row == 2 && col == 0) ||
        (row == 0 && col == 2) ||
        (row == 2 && col == 4) ||
        (row == 4 && col == 2) ||
        (row == 2 && col == 2)) {
      return BoxDecoration(
        color: Colors.grey,
        border: Border.all(color: Colors.black),
      );
    }

    return BoxDecoration(
      color: isTarget ? Colors.lightBlueAccent : const Color(0xFFFFF8E1),
      border: Border.all(color: Colors.black),
    );
  }

  Widget _buildPiece(Color color, bool highlight, int index, Function()? onTap) {
    return GestureDetector(
      onTap: highlight ? onTap : null,
      child: CustomPaint(
        size: const Size(24, 28),
        painter: PiecePainter(color: color, highlight: highlight),
      ),
    );
  }


  List<Widget> buildAllPieces() {
    List<Widget> widgets = [];
    Map<String, int> cellCounts = {};
    final movableIndexes = controller.getMovablePieceIndexes();
    List<Map<String, dynamic>> destinationPieces = [];

    for (final player in controller.allPlayersMap.values) {
      final pieces = player.pieces;
      final outerPath = player.outerPath;
      final innerPath = player.innerPath;
      final hasMadeKill = player.hasMadeKill;
      final home = player.homeCoordinate;
      final color = (player.color);

      for (int i = 0; i < pieces.length; i++) {
        final piece = pieces[i];
        List<int> visualPos;
        double offsetX = 0, offsetY = 0;

        if (piece.hasReachedDestination) {
          destinationPieces.add({'color': color, 'home': home});
          continue;
        } else if (piece.position == -1) {
          visualPos = home;
          int offsetIndex = i % 4;
          switch (offsetIndex) {
            case 0: offsetX = -cellSize / 4; offsetY = -cellSize / 4; break;
            case 1: offsetX = cellSize / 4; offsetY = -cellSize / 4; break;
            case 2: offsetX = -cellSize / 4; offsetY = cellSize / 4; break;
            case 3: offsetX = cellSize / 4; offsetY = cellSize / 4; break;
          }
        } else {
          final path = hasMadeKill ? (outerPath + innerPath) : outerPath;
          visualPos = piece.getCurrentPosition(path);

          String cellKey = "${visualPos[0]}-${visualPos[1]}";
          int offsetCount = cellCounts[cellKey] ?? 0;
          cellCounts[cellKey] = offsetCount + 1;

          offsetX = (offsetCount % 2) * (cellSize / 6);
          offsetY = (offsetCount ~/ 2) * (cellSize / 6);
        }

        final row = visualPos[0];
        final col = visualPos[1];

        bool highlight = (player == controller.activePlayer && movableIndexes.contains(i));

        widgets.add(
          Positioned(
            left: col * cellSize + (cellSize / 2) + offsetX - 10,
            top: row * cellSize + (cellSize / 2) + offsetY - 10,
            child: _buildPiece(color, highlight, i, () => onPieceTap(i)),
          ),
        );
      }
    }

    // Final Destination Rendering (normal piece style)
    if (destinationPieces.isNotEmpty) {
      Map<String, List<Color>> groupedByHome = {};

      for (var entry in destinationPieces) {
        final color = entry['color'] as Color;
        final List<int> home = List<int>.from(entry['home'] as List);
        final key = '${home[0]}-${home[1]}';
        groupedByHome.putIfAbsent(key, () => []).add(color);
      }

      groupedByHome.forEach((homeKey, colors) {
        final parts = homeKey.split('-');
        final row = int.tryParse(parts[0]) ?? 2;
        final col = int.tryParse(parts[1]) ?? 2;

        Offset baseOffset;
        Offset Function(int) getOffset;

        if (row == 0 && col == 2) {
          baseOffset = const Offset(0, -20);
          getOffset = (i) => Offset((i - (colors.length - 1) / 2) * 12, 0);
        } else if (row == 4 && col == 2) {
          baseOffset = const Offset(0, 20);
          getOffset = (i) => Offset((i - (colors.length - 1) / 2) * 12, 0);
        } else if (row == 2 && col == 0) {
          baseOffset = const Offset(-20, 0);
          getOffset = (i) => Offset(0, (i - (colors.length - 1) / 2) * 12);
        } else if (row == 2 && col == 4) {
          baseOffset = const Offset(20, 0);
          getOffset = (i) => Offset(0, (i - (colors.length - 1) / 2) * 12);
        } else {
          baseOffset = Offset.zero;
          getOffset = (_) => Offset.zero;
        }

        for (int i = 0; i < colors.length; i++) {
          final color = colors[i];
          final offset = baseOffset + getOffset(i);

          widgets.add(
            Positioned(
              left: 2 * cellSize + (cellSize / 2) - 10 + offset.dx,
              top: 2 * cellSize + (cellSize / 2) - 10 + offset.dy,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 2,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      });
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: cellSize * 5,
        height: cellSize * 5,
        child: GestureDetector(
          onTapUp: (details) {
            final local = details.localPosition;
            final col = (local.dx / cellSize).floor();
            final row = (local.dy / cellSize).floor();
            if (onCellTap != null) {
              onCellTap!(row, col);
            }
          },
          child: Stack(
            children: [
              Column(
                children: List.generate(5, (row) {
                  return Row(
                    children: List.generate(5, (col) {
                      final isCrossCell = (row == 2 && col == 0) ||
                          (row == 0 && col == 2) ||
                          (row == 2 && col == 4) ||
                          (row == 4 && col == 2) ||
                          (row == 2 && col == 2);
                      return Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: _getCellDecoration(row, col),
                        child: isCrossCell
                            ? Center(
                          child: CustomPaint(
                            painter: XPainter(),
                            size: Size(cellSize - 10, cellSize - 10),
                          ),
                        )
                            : null,
                      );
                    }),
                  );
                }),
              ),
              ...buildAllPieces(),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ Triangle Painter (final destination cell mark)
class XPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;

    canvas.drawLine(Offset(0, 0), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
class PiecePainter extends CustomPainter {
  final Color color;
  final bool highlight;

  PiecePainter({required this.color, this.highlight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.8),
          color,
          Colors.black.withOpacity(0.4),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Base - rounded bottom
    path.moveTo(size.width * 0.2, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.5, size.height, size.width * 0.8, size.height * 0.8);

    // Body
    path.lineTo(size.width * 0.8, size.height * 0.4);
    path.arcToPoint(
      Offset(size.width * 0.2, size.height * 0.4),
      radius: Radius.circular(size.width * 0.3),
      clockwise: false,
    );
    path.close();

    canvas.drawPath(path, paint);

    if (highlight) {
      final border = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawPath(path, border);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
