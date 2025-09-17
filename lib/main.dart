import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const RockPaperScissorsApp());
}

class RockPaperScissorsApp extends StatelessWidget {
  const RockPaperScissorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Камень, ножницы, бумага',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int playerScore = 0;
  int aiScore = 0;
  int maxScore = 3;
  String? playerChoice;
  String? aiChoice;
  String resultText = '';
  bool gameEnded = false;

  final List<String> choices = ['⛰', '📄', '✂️'];
  final Random random = Random();

  void playRound(int playerIndex) {
    if (gameEnded) return;

    int aiIndex = random.nextInt(3);
    playerChoice = choices[playerIndex];
    aiChoice = choices[aiIndex];

    String result;

    if (playerIndex == aiIndex) {
      result = 'Ничья!';
    } else if ((playerIndex == 0 && aiIndex == 2) || // камень vs ножницы
        (playerIndex == 1 && aiIndex == 0) || // бумага vs камень
        (playerIndex == 2 && aiIndex == 1)) { // ножницы vs бумага
      result = 'Вы выиграли раунд!';
      playerScore++;
    } else {
      result = 'Вы проиграли раунд!';
      aiScore++;
    }

    setState(() {
      resultText = result;
      if (playerScore == maxScore || aiScore == maxScore) {
        gameEnded = true;
        showEndGameDialog();
      }
    });
  }

  void showEndGameDialog() {
    String winner = playerScore == maxScore ? 'Вы победили!' : 'ИИ победил!';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Игра окончена'),
        content: Text(winner),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetGame();
            },
            child: const Text('Новая игра'),
          ),
        ],
      ),
    );
  }

  void resetGame() {
    setState(() {
      playerScore = 0;
      aiScore = 0;
      playerChoice = null;
      aiChoice = null;
      resultText = '';
      gameEnded = false;
    });
  }

  void openSettings() async {
    int? newMaxScore = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(currentMaxScore: maxScore),
      ),
    );

    if (newMaxScore != null && newMaxScore != maxScore) {
      setState(() {
        maxScore = newMaxScore;
        resetGame();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Камень, ножницы, бумага'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Вы', style: TextStyle(fontSize: 16)),
                        Text('$playerScore',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text('до $maxScore', style: TextStyle(color: Colors.grey[600])),
                    Column(
                      children: [
                        const Text('ИИ', style: TextStyle(fontSize: 16)),
                        Text('$aiScore',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Результат последнего раунда
            if (playerChoice != null && aiChoice != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text('Вы'),
                      Text(playerChoice!, style: const TextStyle(fontSize: 40)),
                    ],
                  ),
                  const Text('VS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Column(
                    children: [
                      const Text('ИИ'),
                      Text(aiChoice!, style: const TextStyle(fontSize: 40)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                resultText,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: resultText.contains('Вы выиграли раунд!')
                      ? Colors.green
                      : resultText.contains('Вы проиграли раунд!')
                      ? Colors.red
                      : Colors.orange,
                ),
              ),
              const SizedBox(height: 32),
            ] else
              const SizedBox(height: 120),

            const Text(
              'Сделайте свой выбор:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (index) {
                return ElevatedButton(
                  onPressed: gameEnded ? null : () => playRound(index),
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size(100, 100),
                    shape: const CircleBorder(),

                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Text(
                        choices[index],
                        style: const TextStyle(fontSize: 45),
                      ),
                    )
                  ),
                );
              }),
            ),

            const Spacer(),

          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openSettings,
        child: const Icon(Icons.settings),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final int currentMaxScore;

  const SettingsScreen({super.key, required this.currentMaxScore});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int maxScore;

  @override
  void initState() {
    super.initState();
    maxScore = widget.currentMaxScore;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Очков для победы',
                style: TextStyle(fontSize: 35, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: maxScore > 1
                        ? () => setState(() => maxScore--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    iconSize: 40,
                  ),
                  const SizedBox(width: 40),
                  Text(
                    '$maxScore',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 40),
                  IconButton(
                    onPressed: maxScore < 20
                        ? () => setState(() => maxScore++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    iconSize: 40,
                  ),
                ],
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  elevation: 5,
                  textStyle: const TextStyle(fontSize: 18),
                ),
                onPressed: () {
                  Navigator.pop(context, maxScore);
                },
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
