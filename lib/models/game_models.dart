import 'dart:math';
import '../core/l10n.dart';

/// Memory Match o'yini uchun model
/// Dam olish vaqtida miyani mashq qildiruvchi o'yin

enum GameDifficulty { easy, medium, hard }

extension GameDifficultyExt on GameDifficulty {
  String get label {
    switch (this) {
      case GameDifficulty.easy:
        return 'Oson';
      case GameDifficulty.medium:
        return "O'rta";
      case GameDifficulty.hard:
        return 'Qiyin';
    }
  }

  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case GameDifficulty.easy:
        return l10n.gameEasy;
      case GameDifficulty.medium:
        return l10n.gameMedium;
      case GameDifficulty.hard:
        return l10n.gameHard;
    }
  }

  String get emoji {
    switch (this) {
      case GameDifficulty.easy:
        return '🌱';
      case GameDifficulty.medium:
        return '🔥';
      case GameDifficulty.hard:
        return '💎';
    }
  }

  int get gridSize {
    switch (this) {
      case GameDifficulty.easy:
        return 4; // 4x3 = 12 cards = 6 pairs
      case GameDifficulty.medium:
        return 4; // 4x4 = 16 cards = 8 pairs
      case GameDifficulty.hard:
        return 4; // 4x5 = 20 cards = 10 pairs
    }
  }

  int get rows {
    switch (this) {
      case GameDifficulty.easy:
        return 3;
      case GameDifficulty.medium:
        return 4;
      case GameDifficulty.hard:
        return 5;
    }
  }

  int get totalCards => gridSize * rows;
  int get totalPairs => totalCards ~/ 2;
}

class MemoryCard {
  final int id;
  final String emoji;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class GameState {
  final GameDifficulty difficulty;
  final List<MemoryCard> cards;
  int moves;
  int matchedPairs;
  int? firstCardIndex;
  int? secondCardIndex;
  bool isProcessing;
  bool isGameOver;
  DateTime startTime;
  Duration? elapsed;
  int bestMoves; // Eng kam qadam
  Duration? bestTime;

  GameState({
    this.difficulty = GameDifficulty.easy,
    List<MemoryCard>? cards,
    this.moves = 0,
    this.matchedPairs = 0,
    this.firstCardIndex,
    this.secondCardIndex,
    this.isProcessing = false,
    this.isGameOver = false,
    DateTime? startTime,
    this.elapsed,
    this.bestMoves = 0,
    this.bestTime,
  })  : cards = cards ?? [],
        startTime = startTime ?? DateTime.now();

  bool get isComplete => matchedPairs == difficulty.totalPairs;

  static List<MemoryCard> generateCards(GameDifficulty difficulty) {
    // Turli kategoriyalardan emojilar
    const allEmojis = [
      // Hayvonlar
      '🐶', '🐱', '🐼', '🦊', '🐸', '🐵', '🦁', '🐯', '🐨', '🐰',
      '🦄', '🐲', '🦋', '🐢', '🐬',
      // Mevalar
      '🍎', '🍊', '🍋', '🍇', '🍓', '🍑', '🍒', '🥝', '🍌', '🫐',
      // Tabiat
      '🌸', '🌻', '🌺', '🍀', '🌈', '⭐', '🌙', '❄️', '🔥', '💧',
    ];

    final numPairs = difficulty.totalPairs;
    final shuffledEmojis = List<String>.from(allEmojis)..shuffle(Random());
    final selectedEmojis = shuffledEmojis.take(numPairs).toList();

    final cards = <MemoryCard>[];
    int id = 0;
    for (final emoji in selectedEmojis) {
      cards.add(MemoryCard(id: id++, emoji: emoji));
      cards.add(MemoryCard(id: id++, emoji: emoji));
    }
    cards.shuffle(Random());
    return cards;
  }
}

/// Matematik tezlik o'yini modeli — raqamli tezlik
class MathChallenge {
  final int num1;
  final int num2;
  final String operator;
  final int correctAnswer;
  final List<int> options;

  MathChallenge({
    required this.num1,
    required this.num2,
    required this.operator,
    required this.correctAnswer,
    required this.options,
  });

  String get question => '$num1 $operator $num2 = ?';

  static MathChallenge generate(int level) {
    final random = Random();
    final operators = ['+', '-', '×'];
    final op = operators[random.nextInt(operators.length.clamp(0, level.clamp(1, 3)))];

    int a, b, answer;
    switch (op) {
      case '+':
        a = random.nextInt(10 * level) + 1;
        b = random.nextInt(10 * level) + 1;
        answer = a + b;
        break;
      case '-':
        a = random.nextInt(10 * level) + 10;
        b = random.nextInt(a) + 1;
        answer = a - b;
        break;
      case '×':
        a = random.nextInt(5 * level) + 1;
        b = random.nextInt(5 * level) + 1;
        answer = a * b;
        break;
      default:
        a = 1;
        b = 1;
        answer = 2;
    }

    // Noto'g'ri javoblar
    final options = <int>{answer};
    while (options.length < 4) {
      final fake = answer + random.nextInt(11) - 5;
      if (fake != answer && fake >= 0) options.add(fake);
    }
    final shuffled = options.toList()..shuffle(random);

    return MathChallenge(
      num1: a,
      num2: b,
      operator: op,
      correctAnswer: answer,
      options: shuffled,
    );
  }
}
