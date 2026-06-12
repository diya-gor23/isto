import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class KaudiRollWidget extends StatefulWidget {
  final Function(int result) onRollComplete;
  final bool isDisabled;

  const KaudiRollWidget({
    super.key,
    required this.onRollComplete,
    this.isDisabled = false,
  });

  @override
  State<KaudiRollWidget> createState() => _KaudiRollWidgetState();
}

class _KaudiRollWidgetState extends State<KaudiRollWidget> {
  List<bool> kaudiStates = [false, false, false, false];
  bool isRolling = false;
  int? finalRoll;

  void rollKaudi() {
    setState(() {
      isRolling = true;
      finalRoll = null;
    });

    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        kaudiStates = List.generate(4, (_) => Random().nextBool());
      });

      if (timer.tick >= 10) {
        timer.cancel();
        final result = _mapResult(kaudiStates.where((k) => k).length);
        setState(() {
          isRolling = false;
          finalRoll = result;
        });
        widget.onRollComplete(result);
      }
    });
  }

  int _mapResult(int upCount) {
    switch (upCount) {
      case 1:
        return 1;
      case 2:
        return 2;
      case 3:
        return 3;
      case 4:
        return 4;
      case 0:
      default:
        return 8;
    }
  }

  Widget buildKaudi(bool isUp) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.all(6),
      width: 30,
      height: 40,
      decoration: BoxDecoration(
        color: isUp ? Colors.white : Colors.brown,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 3,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: Center(
        child: isUp
            ? const Icon(Icons.arrow_upward, size: 16, color: Colors.black)
            : const Icon(Icons.arrow_downward, size: 16, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          children: kaudiStates.map(buildKaudi).toList(),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: isRolling || widget.isDisabled ? null : rollKaudi,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          ),
          child: const Text("Roll Kaudi"),
        )
      ],
    );
  }
}
