import 'dart:math';

class MathQuestion {
  final int a;
  final int b;
  final int c;
  final int hiddenIndex; // 0=a,1=b,2=c

  MathQuestion(this.a, this.b, this.c, this.hiddenIndex);

  factory MathQuestion.generate({String level = 'easy'}) {
    final random = Random();
    int maxSum;
    switch (level) {
      case 'medium':
        maxSum = 20;
        break;
      case 'hard':
        maxSum = 50;
        break;
      default:
        maxSum = 10;
    }
    int a = random.nextInt(maxSum + 1); // 0..maxSum
    int b = random.nextInt(maxSum + 1 - a); // ensure a+b <= maxSum
    int c = a + b;
    int hidden = random.nextInt(3);
    return MathQuestion(a, b, c, hidden);
  }

  String get display {
    String aa = hiddenIndex == 0 ? '?' : a.toString();
    String bb = hiddenIndex == 1 ? '?' : b.toString();
    String cc = hiddenIndex == 2 ? '?' : c.toString();
    return '$aa + $bb = $cc';
  }

  bool checkAnswer(int value) {
    if (hiddenIndex == 0) return value == (c - b);
    if (hiddenIndex == 1) return value == (c - a);
    return value == (a + b);
  }
}
