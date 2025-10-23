import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'models/math_question.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:async';

class QuizScreen extends StatefulWidget {
  final String level;
  const QuizScreen({super.key, this.level = 'easy'});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int timeLeft = 20;
  Timer? timer;
  int wrongCount = 0;

  void showHint() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Gợi ý'),
            content: const Text('Đáp án sẽ được hiển thị ở đây.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Đóng'),
              ),
            ],
          ),
    );

    /* int answer;
    if (current.hiddenIndex == 0) {
      answer = current.c - current.b;
    } else if (current.hiddenIndex == 1) {
      answer = current.c - current.a;
    } else {
      answer = current.a + current.b;
    }
    setState(() {
      hint = answer.toString();
    }); */
  }

  String? hint;
  bool showEffect = false;
  bool effectIsCorrect = true;
  late Box box;
  late MathQuestion current;
  String userInput = '';
  int score = 0;
  int highScore = 0;
  late AudioPlayer player;
  String dbPath = '';

  @override
  void initState() {
    super.initState();
    player = AudioPlayer();
    box = Hive.box('mathBox');
    score = box.get('score', defaultValue: 0);
    highScore = box.get('highScore', defaultValue: 0);
    current = MathQuestion.generate(level: widget.level);
    _getDbPath();
    startTimer();
  }

  Future<void> _getDbPath() async {
    try {
      final dir = await getApplicationSupportDirectory();
      setState(() {
        dbPath = dir.path;
      });
    } catch (_) {}
  }

  void addDigit(String digit) {
    if (userInput.length >= 2) return; // giới hạn 2 chữ số
    setState(() => userInput += digit);
  }

  void deleteDigit() {
    if (userInput.isEmpty) return;
    setState(() => userInput = userInput.substring(0, userInput.length - 1));
  }

  Future<void> checkAnswer() async {
    if (userInput.isEmpty) return;
    int val = int.tryParse(userInput) ?? -999;
    bool correct = current.checkAnswer(val);
    await player.play(
      AssetSource(correct ? 'sounds/correct.wav' : 'sounds/wrong.wav'),
    );
    if (correct) {
      setState(() {
        score++;
        box.put('score', score);
        if (score > highScore) {
          highScore = score;
          box.put('highScore', highScore);
        }
      });
      wrongCount = 0;
    } else {
      setState(() {
        wrongCount++;
      });
      if (wrongCount >= 5) {
        await showLoseDialog();
        return;
      }
    }
    setState(() {
      showEffect = true;
      effectIsCorrect = correct;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      showEffect = false;
    });
    nextQuestion();
  }

  void nextQuestion() {
    timer?.cancel();
    setState(() {
      userInput = '';
      current = MathQuestion.generate(level: widget.level);
      hint = null;
      timeLeft = 20;
    });
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft > 0) {
        setState(() {
          timeLeft--;
        });
      } else {
        t.cancel();
        showTimeUp();
      }
    });
  }

  Future<void> showTimeUp() async {
    setState(() {
      showEffect = true;
      effectIsCorrect = false;
      wrongCount++;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      showEffect = false;
    });
    if (wrongCount >= 5) {
      await showLoseDialog();
      return;
    }
    nextQuestion();
  }

  Future<void> showLoseDialog() async {
    timer?.cancel();
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            title: const Text('Bạn đã thua cuộc!'),
            content: Text('Bạn đã trả lời sai 5 lần. Điểm của bạn: $score'),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    score = 0;
                    wrongCount = 0;
                    userInput = '';
                    current = MathQuestion.generate(level: widget.level);
                    hint = null;
                    timeLeft = 20;
                  });
                  startTimer();
                },
                child: const Text('Chơi lại'),
              ),
            ],
          ),
    );
  }

  Widget buildKey(String label, {Color? color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color ?? Colors.indigo,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        width: 70,
        height: 70,
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, color: Colors.white),
        ),
      ),
    );
  }

  @override
  void dispose() {
    player.dispose();
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo[50],
      appBar: AppBar(title: const Text('Phép cộng vui (≤10)')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer, color: Colors.red),
                    const SizedBox(width: 6),
                    Text(
                      'Thời gian: $timeLeft giây',
                      style: TextStyle(
                        fontSize: 22,
                        color: timeLeft <= 20 ? Colors.red : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  current.display,
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Nhập đáp án bằng bàn phím dưới đây:',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    userInput.isEmpty ? '—' : userInput,
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Gợi ý: Đáp án là $hint',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Sai: $wrongCount/5',
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),

                // Keyboard
                // Keyboard
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 1; i <= 9; i++)
                      buildKey('$i', onTap: () => addDigit('$i')),
                    buildKey('⌫', color: Colors.red, onTap: deleteDigit),
                    buildKey('0', onTap: () => addDigit('0')),
                    buildKey('OK', color: Colors.green, onTap: checkAnswer),
                    buildKey('Gợi ý', color: Colors.orange, onTap: showHint),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Kỷ lục: $highScore',
                  style: const TextStyle(fontSize: 16, color: Colors.orange),
                ),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          score = 0;
                          box.put('score', score);
                        });
                      },
                      child: const Text('Reset điểm'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        // Thoát game
                        Navigator.of(context).maybePop();
                      },
                      child: const Text('Thoát game'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (dbPath.isNotEmpty) ...[
                  Text(
                    'DB path: $dbPath',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
          if (showEffect) ...[
            Positioned.fill(
              child: Container(
                color: (effectIsCorrect ? Colors.green : Colors.red)
                    .withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        effectIsCorrect
                            ? 'assets/lottie/correct.json'
                            : 'assets/lottie/wrong.json',
                        width: 180,
                        repeat: false,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        effectIsCorrect ? '🎉 Đúng rồi!' : '😢 Sai rồi',
                        style: const TextStyle(
                          fontSize: 38,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
