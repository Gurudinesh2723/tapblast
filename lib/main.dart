import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: GameScreen()));
}

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int score = 0;
  int coins = 0;
  int time = 30;
  int level = 1;

  bool isGameOver = false;
  bool gameStarted = false; // 🔥 NEW

  int combo = 0;
  DateTime lastTapTime = DateTime.now();

  Map<int, Color> tileColors = {};

  List<String> emojis = [
    "🐸",
    "🚀",
    "🍕",
    "🎯",
    "🎮",
    "⭐",
    "🦊",
    "🎸",
    "🌈",
    "🔥",
    "🍩",
    "🐼",
    "🐶",
    "🍎",
    "⚽",
    "🎲",
  ];

  String targetEmoji = "🐸";
  int targetCount = 3;

  List<String> gridItems = [];

  Timer? timer;

  final int rows = 6;
  final int cols = 5;

  @override
  void initState() {
    super.initState();
    generateGrid();
  }

  void startGame() {
    timer?.cancel();

    setState(() {
      score = 0;
      coins = 0;
      level = 1;
      isGameOver = false;
      gameStarted = true; // 🔥 hide button
      combo = 0;
      time = 30;
    });

    generateGrid();

    timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (!mounted) return;

      if (time <= 0) {
        t.cancel();
        setState(() {
          isGameOver = true;
          gameStarted = false; // 🔥 show button again
        });
        return;
      }

      setState(() {
        time--;
      });
    });
  }

  void generateGrid() {
    final random = Random();

    targetEmoji = emojis[random.nextInt(emojis.length)];
    targetCount = min(3 + level, 12);

    tileColors.clear();

    gridItems = List.generate(rows * cols, (index) {
      if (index < targetCount) return targetEmoji;
      return emojis[random.nextInt(emojis.length)];
    });

    gridItems.shuffle();
  }

  void onTapItem(int index) {
    if (isGameOver || !gameStarted) return;

    DateTime now = DateTime.now();
    int diff = now.difference(lastTapTime).inMilliseconds;

    if (gridItems[index] == targetEmoji) {
      if (diff < 600) {
        combo++;
      } else {
        combo = 1;
      }

      lastTapTime = now;

      int bonus = combo > 3 ? combo : 0;

      setState(() {
        score += 1 + bonus;
        coins += 1;
        targetCount--;

        tileColors[index] = Colors.greenAccent;

        gridItems[index] = emojis[Random().nextInt(emojis.length)];

        if (targetCount == 0) {
          level++;
          coins += 5;
          generateGrid();
        }
      });
    } else {
      setState(() {
        combo = 0;
        time = max(0, time - 1);
        tileColors[index] = Colors.redAccent;
      });
    }

    Future.delayed(Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          tileColors.remove(index);
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: Text("TapBlast"),
      ),
      body: Stack(
        children: [
          Center(
            child: Container(
              width: 360,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        infoBox("Score", score.toString()),
                        infoBox("Level", level.toString()),
                        infoBox("Time", time.toString()),
                        infoBox("Combo", combo.toString()),
                      ],
                    ),

                    SizedBox(height: 15),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Tap all: $targetEmoji ($targetCount left)",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),

                    SizedBox(height: 10),

                    LinearProgressIndicator(
                      value: time / 30,
                      color: Colors.greenAccent,
                      backgroundColor: Colors.grey[800],
                    ),

                    SizedBox(height: 15),

                    Expanded(
                      child: GridView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: rows * cols,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => onTapItem(index),
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: tileColors[index] ?? Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  gridItems[index],
                                  style: TextStyle(fontSize: 22),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 10),

                    // 🔥 SHOW BUTTON ONLY WHEN NOT PLAYING
                    if (!gameStarted)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: startGame,
                          child: Text("Start Game"),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // 🔥 GAME OVER SCREEN
          if (isGameOver)
            Container(
              color: Colors.black.withOpacity(0.95),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Time's up!",
                      style: TextStyle(color: Colors.white, fontSize: 28),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Score: $score",
                      style: TextStyle(color: Colors.white, fontSize: 40),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Coins: $coins 💰",
                      style: TextStyle(color: Colors.amber),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: startGame,
                      child: Text("Play again"),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget infoBox(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: TextStyle(color: Colors.white, fontSize: 18)),
      ],
    );
  }
}
