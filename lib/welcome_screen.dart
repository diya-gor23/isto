import 'package:flutter/material.dart';
import 'game_screen.dart';
//import 'package:audioplayers/audioplayers.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int? selectedPlayerCount;
  final List<Map<String, String>> playerInfo = [];
  final List<String> allColors = ['Red', 'Green', 'Yellow', 'Blue'];
  List<String?> selectedColors = [];
  final nameControllers = <TextEditingController>[];

  //final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isSoundPlaying = true;

  @override
  void initState() {
    super.initState();
    playBackgroundMusic();
  }

  Future<void> playBackgroundMusic() async {
    //await _audioPlayer.setSource(AssetSource('main.mp3'));
    //await _audioPlayer.setReleaseMode(ReleaseMode.loop);
   // _audioPlayer.resume();
  }

  void toggleSound() {
    setState(() {
      _isSoundPlaying = !_isSoundPlaying;
    });
   // _isSoundPlaying ? _audioPlayer.resume() : _audioPlayer.pause();
  }

  void onStartGame() {
    bool allFilled = true;
    for (int i = 0; i < selectedPlayerCount!; i++) {
      if (nameControllers[i].text.isEmpty || selectedColors[i] == null) {
        allFilled = false;
        break;
      }
    }

    if (allFilled) {
      playerInfo.clear();
      for (int i = 0; i < selectedPlayerCount!; i++) {
        playerInfo.add({
          "name": nameControllers[i].text,
          "color": selectedColors[i]!,
        });
      }

     // _audioPlayer.stop(); // Stop sound

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => GameScreen(playerData: playerInfo),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all names and select unique colors")),
      );
    }
  }

  @override
  void dispose() {
   // _audioPlayer.dispose();
    for (var controller in nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer( // ☰ Hamburger drawer
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: Text("Profile", style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text("User Profile"),
              onTap: () {
                Navigator.pop(context);
                // Navigate to profile or login if needed
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            icon: Icon(_isSoundPlaying ? Icons.volume_up : Icons.volume_off),
            onPressed: toggleSound,
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB993D6), Color(0xFF8CA6DB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: selectedPlayerCount == null
                ? buildPlayerCountSelection()
                : buildPlayerDetailsForm(),
          ),
        ),
      ),
    );
  }

  Widget buildPlayerCountSelection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Welcome to ISTO",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        const Text(
          "Select number of players:",
          style: TextStyle(fontSize: 20, color: Colors.white),
        ),
        const SizedBox(height: 20),
        for (int i in [2, 3, 4])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedPlayerCount = i;
                  nameControllers.clear();
                  selectedColors = List.filled(i, null);
                  for (int j = 0; j < i; j++) {
                    nameControllers.add(TextEditingController());
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text("$i Players", style: const TextStyle(fontSize: 18)),
            ),
          ),
      ],
    );
  }

  Widget buildPlayerDetailsForm() {
    return Column(
      children: [
        const Text(
          "Enter Player Details:",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          itemCount: selectedPlayerCount!,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return Card(
              color: Colors.white.withOpacity(0.9),
              margin: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: buildPlayerInput(index),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                // 👈 Reset and go back to player count selection
                setState(() {
                  selectedPlayerCount = null;
                });
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text("Back"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: onStartGame,
              icon: const Icon(Icons.play_arrow),
              label: const Text("Start Game", style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildPlayerInput(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Player ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: nameControllers[index],
          decoration: const InputDecoration(labelText: 'Enter Name'),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedColors[index],
          hint: const Text("Select Color"),
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: allColors
              .where((color) =>
          !selectedColors.contains(color) || selectedColors[index] == color)
              .map((color) => DropdownMenuItem<String>(
            value: color,
            child: Text(color),
          ))
              .toList(),
          onChanged: (value) {
            setState(() {
              selectedColors[index] = value;
            });
          },
        ),
      ],
    );
  }
}
