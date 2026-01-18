import '../../core/constants/app_constants.dart';
import '../../data/models/game_session_model.dart';

/// Result of a guess validation
enum GuessResult { correct, incorrect, alreadyRevealed, gameOver, gameWon }

/// Use case for validating player guesses
class ValidateGuess {
  /// Validate a letter guess for the selected cell
  /// Returns the result and updated game session
  (GuessResult, GameSession) call(GameSession session, String guessedLetter) {
    final selectedIndex = session.selectedCellIndex;
    if (selectedIndex == null) {
      return (GuessResult.incorrect, session);
    }

    final cell = session.cells[selectedIndex];
    if (cell.isPunctuation) {
      return (GuessResult.incorrect, session);
    }

    // Check if already revealed
    if (cell.isRevealed) {
      return (GuessResult.alreadyRevealed, session);
    }

    // Check if guess is correct
    if (guessedLetter.toUpperCase() == cell.letter) {
      // Correct guess - reveal only this cell
      final updatedCells = List<PuzzleCell>.from(session.cells);
      updatedCells[selectedIndex] = PuzzleCell(
        letter: cell.letter,
        numberCode: cell.numberCode,
        position: cell.position,
        revealedLetter: cell.letter,
      );

      final updatedSession = session.copyWith(
        cells: updatedCells,
        clearSelection: true,
      );

      // Check if game is won
      if (updatedSession.isGameComplete) {
        return (
          GuessResult.gameWon,
          updatedSession.copyWith(isCompleted: true, isWon: true),
        );
      }

      return (GuessResult.correct, updatedSession);
    } else {
      // Incorrect guess
      final newMistakes = session.mistakes + 1;

      if (newMistakes >= session.maxMistakes) {
        return (
          GuessResult.gameOver,
          session.copyWith(
            mistakes: newMistakes,
            isCompleted: true,
            isWon: false,
          ),
        );
      }

      return (GuessResult.incorrect, session.copyWith(mistakes: newMistakes));
    }
  }

  /// Calculate reward based on performance
  ({int xp, int coins}) calculateReward(GameSession session) {
    if (!session.isWon) {
      return (xp: 0, coins: 0);
    }

    if (session.mistakes == 0) {
      return (xp: RewardConfig.perfectXp, coins: RewardConfig.perfectCoins);
    } else if (session.mistakes <= 2) {
      return (xp: RewardConfig.goodXp, coins: RewardConfig.goodCoins);
    } else {
      return (xp: RewardConfig.completedXp, coins: RewardConfig.completedCoins);
    }
  }
}
