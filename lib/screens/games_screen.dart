import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/storage_service.dart';
import '../core/sound_service.dart';
import '../models/game_models.dart';
import '../widgets/glass_card.dart';
import '../providers/timer_provider.dart';
import '../core/l10n.dart';
import 'home_screen.dart';

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final l10n = ref.watch(l10nProvider);
    if (timerState.mode == TimerMode.focus && timerState.isRunning) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_clock, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                l10n.gameLockedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.gameLockedDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: context.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: AppColors.focusGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: context.textMuted,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              tabs: [
                Tab(text: l10n.gameMemoryTab),
                Tab(text: l10n.gameMathTab),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              _MemoryGameTab(),
              _MathGameTab(),
            ],
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MEMORY MATCH GAME
// ═══════════════════════════════════════════════════════════════════════════════

class _MemoryGameTab extends ConsumerStatefulWidget {
  const _MemoryGameTab();

  @override
  ConsumerState<_MemoryGameTab> createState() => _MemoryGameTabState();
}

class _MemoryGameTabState extends ConsumerState<_MemoryGameTab>
    with AutomaticKeepAliveClientMixin {
  GameDifficulty _difficulty = GameDifficulty.easy;
  late GameState _gameState;
  Timer? _flipTimer;
  bool _gameStarted = false;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    _gameState = GameState(
      difficulty: _difficulty,
      cards: GameState.generateCards(_difficulty),
    );
    _gameStarted = false;
    _stopwatch.reset();
    _uiTimer?.cancel();
  }

  void _startTimer() {
    _stopwatch.start();
    _uiTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _onCardTap(int index) {
    if (!_gameStarted) {
      _gameStarted = true;
      _startTimer();
    }

    if (_gameState.isProcessing) {
      return;
    }
    if (_gameState.cards[index].isFlipped ||
        _gameState.cards[index].isMatched) {
      return;
    }

    AppHaptics.light();
    setState(() {
      _gameState.cards[index].isFlipped = true;

      if (_gameState.firstCardIndex == null) {
        _gameState.firstCardIndex = index;
      } else {
        _gameState.secondCardIndex = index;
        _gameState.moves++;
        _gameState.isProcessing = true;

        final first = _gameState.cards[_gameState.firstCardIndex!];
        final second = _gameState.cards[index];

        if (first.emoji == second.emoji) {
          // Mos keldi!
          AppHaptics.medium();
          first.isMatched = true;
          second.isMatched = true;
          _gameState.matchedPairs++;
          _gameState.firstCardIndex = null;
          _gameState.secondCardIndex = null;
          _gameState.isProcessing = false;

          if (_gameState.isComplete) {
            _stopwatch.stop();
            _uiTimer?.cancel();
            _gameState.isGameOver = true;
            _gameState.elapsed = _stopwatch.elapsed;
            _saveScore();
          }
        } else {
          // Mos kelmadi — 800ms dan keyin yashirish
          _flipTimer = Timer(const Duration(milliseconds: 800), () {
            if (mounted) {
              setState(() {
                first.isFlipped = false;
                second.isFlipped = false;
                _gameState.firstCardIndex = null;
                _gameState.secondCardIndex = null;
                _gameState.isProcessing = false;
              });
            }
          });
        }
      }
    });
  }

  void _saveScore() async {
    final existing =
        StorageService.getGameBestScores('memory_${_difficulty.name}');
    final bestMoves = existing['bestMoves'] as int? ?? 999;
    final bestTimeMs = existing['bestTimeMs'] as int? ?? 999999;
    final totalPlayed = existing['totalPlayed'] as int? ?? 0;

    final newBest = <String, dynamic>{
      'bestMoves': _gameState.moves < bestMoves ? _gameState.moves : bestMoves,
      'bestTimeMs': _stopwatch.elapsedMilliseconds < bestTimeMs
          ? _stopwatch.elapsedMilliseconds
          : bestTimeMs,
      'totalPlayed': totalPlayed + 1,
    };

    await StorageService.saveGameScore('memory_${_difficulty.name}', newBest);
  }

  @override
  void dispose() {
    _flipTimer?.cancel();
    _uiTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ref.listen<int>(homeTabIndexProvider, (prev, next) {
      if (next != 2 && _stopwatch.isRunning) {
        _stopwatch.stop();
        _uiTimer?.cancel();
      } else if (next == 2 &&
          _gameStarted &&
          !_gameState.isComplete &&
          !_stopwatch.isRunning) {
        _startTimer();
      }
    });
    final l10n = ref.watch(l10nProvider);

    if (_gameState.isGameOver) {
      return _buildGameComplete(l10n);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Qiyinlik tanlash + Qayta boshlash
              Row(
                children: [
                  Expanded(child: _buildDifficultySelector(l10n)),
                  if (_gameStarted && !_gameState.isComplete) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        _flipTimer?.cancel();
                        _stopwatch.stop();
                        setState(() => _initGame());
                      },
                      icon: Icon(Icons.refresh_rounded, color: context.textMuted),
                      style: IconButton.styleFrom(
                        backgroundColor: context.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Statistika
              _buildGameStats(l10n),
              const SizedBox(height: 16),
            ],
          ),
        ),

        // O'yin maydoni — Expanded bilan to'liq joy egallaydi
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _buildGameGrid(),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySelector(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: GameDifficulty.values.map((d) {
          final selected = d == _difficulty;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (_gameStarted) return;
                AppHaptics.selection();
                setState(() {
                  _difficulty = d;
                  _initGame();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(colors: [
                          AppColors.longBreakStart.withValues(alpha: 0.3),
                          AppColors.longBreakEnd.withValues(alpha: 0.15),
                        ])
                      : null,
                  borderRadius: BorderRadius.circular(10),
                  border: selected
                      ? Border.all(
                          color:
                              AppColors.longBreakStart.withValues(alpha: 0.4))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(d.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        d.getLabel(l10n),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.longBreakStart
                              : context.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGameStats(AppLocalizations l10n) {
    final elapsed = _stopwatch.elapsed;
    final formatted =
        '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('👆', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  '${_gameState.moves}',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    l10n.gameMoves,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('⏱️', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatted,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🃏', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${_gameState.matchedPairs}/${_difficulty.totalPairs}',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGameGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _difficulty.gridSize,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: _gameState.cards.length,
      itemBuilder: (context, index) {
        final card = _gameState.cards[index];
        return _MemoryCardWidget(
          card: card,
          onTap: () => _onCardTap(index),
        );
      },
    );
  }

  Widget _buildGameComplete(AppLocalizations l10n) {
    final elapsed = _gameState.elapsed ?? _stopwatch.elapsed;
    final formatted =
        '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';

    // Yulduzlar hisoblash
    int stars;
    final perfectMoves = _difficulty.totalPairs;
    final moveRatio = _gameState.moves / perfectMoves;
    if (moveRatio <= 1.5) {
      stars = 3;
    } else if (moveRatio <= 2.5) {
      stars = 2;
    } else {
      stars = 1;
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Yulduzlar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 500 + i * 200),
                  curve: Curves.elasticOut,
                  builder: (_, value, child) => Transform.scale(
                    scale: value,
                    child: Text(
                      i < stars ? '⭐' : '☆',
                      style: TextStyle(
                        fontSize: 48,
                        color: i < stars ? null : context.textMuted,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.gameCongrats,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.gameFoundAllPairs,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            // Natijalar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _ResultRow(
                    emoji: '👆',
                    label: l10n.gameMovesLabel,
                    value: '${_gameState.moves}',
                  ),
                  const SizedBox(height: 12),
                  _ResultRow(
                    emoji: '⏱️',
                    label: l10n.gameTimeLabel,
                    value: formatted,
                  ),
                  const SizedBox(height: 12),
                  _ResultRow(
                    emoji: '⭐',
                    label: l10n.gameStarsLabel,
                    value: '$stars/3',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    setState(() => _initGame());
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l10n.gamePlayAgain),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryCardWidget extends StatelessWidget {
  final MemoryCard card;
  final VoidCallback onTap;

  const _MemoryCardWidget({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRevealed = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: isRevealed
              ? (card.isMatched
                  ? LinearGradient(
                      colors: [
                        AppColors.success.withValues(alpha: 0.3),
                        AppColors.successLight.withValues(alpha: 0.15),
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.2),
                        AppColors.primaryLight.withValues(alpha: 0.1),
                      ],
                    ))
              : null,
          color: isRevealed ? null : context.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: card.isMatched
                ? AppColors.success.withValues(alpha: 0.5)
                : isRevealed
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : context.dividerColor,
            width: 1.5,
          ),
          boxShadow: card.isMatched
              ? [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.2),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isRevealed
                ? Text(
                    card.emoji,
                    key: const ValueKey('emoji'),
                    style: const TextStyle(fontSize: 28),
                  )
                : Text(
                    '❓',
                    key: const ValueKey('question'),
                    style: TextStyle(
                      fontSize: 24,
                      color: context.textMuted,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MATH SPEED CHALLENGE
// ═══════════════════════════════════════════════════════════════════════════════

class _MathGameTab extends ConsumerStatefulWidget {
  const _MathGameTab();

  @override
  ConsumerState<_MathGameTab> createState() => _MathGameTabState();
}

class _MathGameTabState extends ConsumerState<_MathGameTab>
    with AutomaticKeepAliveClientMixin {
  bool _gameStarted = false;
  int _score = 0;
  int _level = 1;
  int _maxLevel = 1;
  int _streak = 0;
  int _totalQuestions = 0;
  int _correctAnswers = 0;
  int _timeRemaining = 60;
  Timer? _timer;
  Timer? _feedbackTimer;
  MathChallenge? _currentChallenge;
  bool? _lastAnswerCorrect;
  bool _gameOver = false;

  @override
  bool get wantKeepAlive => true;

  void _startMathTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _timeRemaining--;
        if (_timeRemaining <= 0) {
          _endGame();
        }
      });
    });
  }

  void _startGame() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    setState(() {
      _gameStarted = true;
      _gameOver = false;
      _score = 0;
      _level = 1;
      _maxLevel = 1;
      _streak = 0;
      _totalQuestions = 0;
      _correctAnswers = 0;
      _timeRemaining = 60;
      _lastAnswerCorrect = null;
      _currentChallenge = MathChallenge.generate(_level);
    });
    _startMathTicker();
  }

  void _answerSelected(int answer) {
    if (_gameOver) return;
    AppHaptics.light();

    _totalQuestions++;
    final correct = answer == _currentChallenge!.correctAnswer;

    setState(() {
      _lastAnswerCorrect = correct;
      if (correct) {
        _correctAnswers++;
        _streak++;
        _score += 10 * _level + (_streak > 3 ? _streak * 2 : 0);
        if (_streak % 5 == 0 && _level < 5) {
          _level++;
          if (_level > _maxLevel) _maxLevel = _level;
        }
        // Bonus vaqt
        _timeRemaining += 2;
      } else {
        _streak = 0;
        if (_level > 1) _level--;
      }
      _currentChallenge = MathChallenge.generate(_level);
    });

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _lastAnswerCorrect = null);
    });
  }

  void _endGame() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    setState(() {
      _gameOver = true;
      _gameStarted = false;
    });
    _saveScore();
  }

  void _saveScore() async {
    final existing = StorageService.getGameBestScores('math_speed');
    final bestScore = (existing['bestScore'] as num?)?.toInt() ?? 0;
    final totalPlayed = (existing['totalPlayed'] as num?)?.toInt() ?? 0;

    final newData = <String, dynamic>{
      'bestScore': _score > bestScore ? _score : bestScore,
      'totalPlayed': totalPlayed + 1,
    };

    await StorageService.saveGameScore('math_speed', newData);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ref.listen<int>(homeTabIndexProvider, (prev, next) {
      if (next != 2 && _gameStarted && !_gameOver) {
        _timer?.cancel();
      } else if (next == 2 &&
          _gameStarted &&
          !_gameOver &&
          (_timer == null || !_timer!.isActive)) {
        _startMathTicker();
      }
    });
    final l10n = ref.watch(l10nProvider);

    if (_gameOver) {
      return _buildMathGameOver(l10n);
    }

    if (!_gameStarted) {
      return _buildMathStart(l10n);
    }

    return _buildMathGameplay(l10n);
  }

  Widget _buildMathStart(AppLocalizations l10n) {
    final bestScores = StorageService.getGameBestScores('math_speed');
    final bestScore = bestScores['bestScore'] as int? ?? 0;
    final totalPlayed = bestScores['totalPlayed'] as int? ?? 0;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧮', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              l10n.gameMathTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.gameMathDesc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: context.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            if (bestScore > 0 || totalPlayed > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (bestScore > 0) ...[
                      const Text('🏆', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        l10n.gameBestScore(bestScore),
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    if (totalPlayed > 0) ...[
                      const SizedBox(width: 16),
                      Text(
                        l10n.gameGamesPlayed(totalPlayed),
                        style: TextStyle(
                          color: context.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _startGame,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.timerStartBtn),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMathGameplay(AppLocalizations l10n) {
    final timeProgress = (_timeRemaining / 60).clamp(0.0, 1.0);
    final timeColor = _timeRemaining <= 10
        ? AppColors.error
        : _timeRemaining <= 20
            ? AppColors.warning
            : AppColors.success;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // Timer va Score
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.timer_rounded, color: timeColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$_timeRemaining',
                        style: TextStyle(
                          color: timeColor,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('💎', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        '$_score',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _streak >= 3
                      ? AppColors.warning.withValues(alpha: 0.15)
                      : context.card,
                  borderRadius: BorderRadius.circular(14),
                  border: _streak >= 3
                      ? Border.all(
                          color: AppColors.warning.withValues(alpha: 0.4))
                      : null,
                ),
                child: Row(
                  children: [
                    Text(
                      _streak >= 5
                          ? '🔥'
                          : _streak >= 3
                              ? '⚡'
                              : '✨',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_streak',
                      style: TextStyle(
                        color: _streak >= 3
                            ? AppColors.warningLight
                            : context.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Timer progress
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: timeProgress,
              minHeight: 6,
              backgroundColor: context.card,
              valueColor: AlwaysStoppedAnimation(timeColor),
            ),
          ),

          const SizedBox(height: 32),

          // Feedback
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 40,
            child: _lastAnswerCorrect != null
                ? Text(
                    _lastAnswerCorrect! ? l10n.gameCorrect : l10n.gameWrong,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _lastAnswerCorrect!
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          const SizedBox(height: 8),

          // Masala
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.12),
                  AppColors.primaryLight.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${l10n.statsLevel} $_level',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _currentChallenge!.question,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Javob variantlari
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.5,
            physics: const NeverScrollableScrollPhysics(),
            children: _currentChallenge!.options.map((opt) {
              return AnimatedPressButton(
                onTap: () => _answerSelected(opt),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$opt',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMathGameOver(AppLocalizations l10n) {
    final accuracy =
        _totalQuestions > 0 ? (_correctAnswers / _totalQuestions * 100) : 0;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧮', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              l10n.gameTimeUp,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _ResultRow(
                      emoji: '💎',
                      label: l10n.gameScoreLabel,
                      value: '$_score'),
                  const SizedBox(height: 12),
                  _ResultRow(
                    emoji: '✅',
                    label: l10n.gameCorrectLabel,
                    value: '$_correctAnswers/$_totalQuestions',
                  ),
                  const SizedBox(height: 12),
                  _ResultRow(
                    emoji: '🎯',
                    label: l10n.gameAccuracyLabel,
                    value: '${accuracy.toStringAsFixed(0)}%',
                  ),
                  const SizedBox(height: 12),
                  _ResultRow(
                    emoji: '📊',
                    label: l10n.gameMaxLevelLabel,
                    value: '$_maxLevel',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _startGame,
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.gamePlayAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String emoji, label, value;

  const _ResultRow({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: context.textMuted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }
}
