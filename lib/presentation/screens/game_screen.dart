import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/quote_model.dart';
import '../../domain/usecases/validate_guess.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/game_board.dart';
import '../widgets/game_header.dart';
import '../widgets/custom_keyboard.dart';

/// Main game screen for playing cryptogram puzzles
class GameScreen extends ConsumerStatefulWidget {
  final Quote quote;
  final int level;
  final bool isDailyChallenge;

  const GameScreen({
    super.key,
    required this.quote,
    required this.level,
    this.isDailyChallenge = false,
  });

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _isHintMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameSessionProvider.notifier).startGame(widget.quote);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider);
    final userProgress = ref.watch(userProgressProvider);

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header
          GameHeader(
            mistakes: session.mistakes,
            maxMistakes: session.maxMistakes,
            levelInfo: widget.isDailyChallenge
                ? '🎯 Tantangan Harian'
                : 'Level ${widget.level}',
            hintsRemaining: userProgress.hints,
            coins: userProgress.coins,
            isHintMode: _isHintMode,
            onHintPressed: () => _toggleHintMode(),
            onBackPressed: () => _showExitConfirmation(),
          ),

          // Hint mode banner
          if (_isHintMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: AppColors.warning.withValues(alpha: 0.2),
              child: Text(
                'Tap kotak yang ingin dibuka (${HintConfig.revealLetterCost} koin)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // Game board
          Expanded(
            child: GameBoard(
              session: session,
              isHintMode: _isHintMode,
              onCellTapped: (cellIndex) {
                if (_isHintMode) {
                  _useHintOnCell(cellIndex);
                } else {
                  ref.read(gameSessionProvider.notifier).selectCell(cellIndex);
                }
              },
            ),
          ),

          // Author info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              '— ${session.quote.author}',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          // Keyboard
          CustomKeyboard(
            onLetterPressed: _onLetterPressed,
            disabledLetters: session.fullyRevealedLetters,
            enabled:
                session.selectedCellIndex != null &&
                !session.isCompleted &&
                !_isHintMode,
          ),
        ],
      ),
    );
  }

  void _toggleHintMode() {
    final userProgress = ref.read(userProgressProvider);

    if (userProgress.hints <= 0) {
      _showNoHintsDialog();
      return;
    }

    setState(() {
      _isHintMode = !_isHintMode;
    });

    if (_isHintMode) {
      ref.read(gameSessionProvider.notifier).clearSelection();
    }
  }

  void _useHintOnCell(int cellIndex) async {
    final session = ref.read(gameSessionProvider);
    if (session == null) return;

    final cell = session.cells[cellIndex];
    if (cell.isPunctuation || cell.isRevealed) {
      _showFeedback('Huruf ini sudah terungkap', AppColors.textSecondary);
      return;
    }

    // Use hint from inventory
    final canUse = await ref.read(userProgressProvider.notifier).useHint();
    if (!canUse) {
      _showNoHintsDialog();
      return;
    }

    ref.read(gameSessionProvider.notifier).revealCell(cellIndex);

    setState(() {
      _isHintMode = false;
    });

    _showFeedback('Huruf terungkap!', AppColors.correct);

    final updatedSession = ref.read(gameSessionProvider);
    if (updatedSession?.isCompleted == true && updatedSession?.isWon == true) {
      _showWinDialog();
    }
  }

  void _onLetterPressed(String letter) {
    final result = ref.read(gameSessionProvider.notifier).makeGuess(letter);

    if (result == null) return;

    switch (result) {
      case GuessResult.correct:
        _showFeedback('Benar!', AppColors.correct);
        break;
      case GuessResult.incorrect:
        _showFeedback('Salah!', AppColors.incorrect);
        break;
      case GuessResult.alreadyRevealed:
        _showFeedback('Sudah terungkap', AppColors.textSecondary);
        break;
      case GuessResult.gameWon:
        _showWinDialog();
        break;
      case GuessResult.gameOver:
        _showGameOverDialog();
        break;
    }
  }

  void _showFeedback(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showWinDialog() {
    final session = ref.read(gameSessionProvider);
    if (session == null) return;

    final reward = ref.read(gameSessionProvider.notifier).getReward();
    // Add reward based on mode
    if (widget.isDailyChallenge) {
      ref
          .read(userProgressProvider.notifier)
          .completeDailyChallenge(
            xp: reward.xp + 50, // Bonus XP for daily
            coins: reward.coins + 25, // Bonus coins for daily
          );
    } else {
      ref
          .read(userProgressProvider.notifier)
          .completeLevel(
            xp: reward.xp,
            coins: reward.coins,
            quoteId: session.quote.id,
          );
    }

    final bonusText = widget.isDailyChallenge ? ' (+Bonus Harian!)' : '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(Icons.celebration, color: AppColors.warning, size: 48),
            const SizedBox(height: 8),
            Text(
              widget.isDailyChallenge
                  ? 'Tantangan Selesai! 🎯'
                  : 'Level ${widget.level} Selesai! 🎉',
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kamu berhasil memecahkan teka-teki!$bonusText',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildRewardItem(
                  Icons.star,
                  '+${reward.xp}${widget.isDailyChallenge ? "+50" : ""} XP',
                ),
                _buildRewardItem(
                  Icons.monetization_on,
                  '+${reward.coins}${widget.isDailyChallenge ? "+25" : ""}',
                ),
              ],
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Lanjut'),
            ),
          ),
        ],
      ),
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(
              Icons.sentiment_dissatisfied,
              color: AppColors.incorrect,
              size: 48,
            ),
            const SizedBox(height: 8),
            const Text('Game Over 😢'),
          ],
        ),
        content: const Text(
          'Kesalahan maksimum tercapai. Coba lagi!',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(gameSessionProvider.notifier).startGame(widget.quote);
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  void _showNoHintsDialog() {
    setState(() {
      _isHintMode = false;
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Petunjuk Habis'),
        content: const Text(
          'Kamu tidak memiliki petunjuk. Beli petunjuk di toko atau kembali ke menu utama.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar dari Game?'),
        content: const Text('Progress permainan ini akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(gameSessionProvider.notifier).endGame();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.incorrect,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.warning, size: 24),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
