import 'package:flutter/material.dart';
import 'game_screen.dart';

class PlayerSetupScreen extends StatefulWidget {
  final int playerCount;

  const PlayerSetupScreen({super.key, required this.playerCount});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final List<Map<String, String>> playerData = [];

  final List<String> availableColors = ['Red', 'Green', 'Yellow', 'Blue'];

  @override
  void initState() {
    super.initState();
    playerData.addAll(List.generate(widget.playerCount, (_) => {"name": "", "color": ""}));
  }

  void _startGame() {
    if (playerData.any((p) => p["name"]!.isEmpty || p["color"]!.isEmpty)) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(playerData: playerData)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Player Setup"),
        backgroundColor: Colors.brown[400],
      ),
      body: ListView.builder(
        itemCount: widget.playerCount,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 10),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Player ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(labelText: "Name"),
                    onChanged: (val) => playerData[index]["name"] = val,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: "Color"),
                    value: playerData[index]["color"]!.isNotEmpty ? playerData[index]["color"] : null,
                    items: availableColors
                        .where((c) => !playerData.any((p) => p["color"] == c))
                        .map((color) => DropdownMenuItem(value: color, child: Text(color)))
                        .toList(),
                    onChanged: (val) => setState(() => playerData[index]["color"] = val!),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _startGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.brown[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text("Start Game", style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
}
