import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/quote_model.dart';
import '../../data/models/game_session_model.dart';
import '../../data/repositories/quote_repository.dart';
import '../../domain/usecases/generate_puzzle.dart';
import '../../domain/usecases/validate_guess.dart';

/// Provider for quote repository
final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  return QuoteRepository();
});

/// Provider for loading all quotes
final quotesProvider = FutureProvider<List<Quote>>((ref) async {
  final repository = ref.watch(quoteRepositoryProvider);
  return repository.loadQuotes();
});

/// Provider for puzzle generator
final generatePuzzleProvider = Provider<GeneratePuzzle>((ref) {
  return GeneratePuzzle();
});

/// Provider for guess validator
final validateGuessProvider = Provider<ValidateGuess>((ref) {
  return ValidateGuess();
});

/// State for current game session
final gameSessionProvider =
    StateNotifierProvider<GameSessionNotifier, GameSession?>((ref) {
      return GameSessionNotifier(
        ref.watch(generatePuzzleProvider),
        ref.watch(validateGuessProvider),
      );
    });

/// Notifier for managing game session state
class GameSessionNotifier extends StateNotifier<GameSession?> {
  final GeneratePuzzle _generatePuzzle;
  final ValidateGuess _validateGuess;

  GameSessionNotifier(this._generatePuzzle, this._validateGuess) : super(null);

  /// Start a new game with a quote
  void startGame(Quote quote) {
    state = _generatePuzzle(quote);
  }

  /// Select a cell by index
  void selectCell(int cellIndex) {
    if (state == null) return;
    final cell = state!.cells[cellIndex];
    if (cell.isPunctuation || cell.isRevealed) return;
    state = state!.copyWith(selectedCellIndex: cellIndex);
  }

  /// Clear selection
  void clearSelection() {
    if (state == null) return;
    state = state!.copyWith(clearSelection: true);
  }

  /// Make a guess for the selected cell
  GuessResult? makeGuess(String letter) {
    if (state == null || state!.selectedCellIndex == null) return null;

    final (result, newState) = _validateGuess(state!, letter);
    state = newState;
    return result;
  }

  /// Reveal a specific cell (for hint)
  void revealCell(int cellIndex) {
    if (state == null) return;

    final cell = state!.cells[cellIndex];
    if (cell.isPunctuation || cell.isRevealed) return;
    if (state!.hintsRemaining <= 0) return;

    final updatedCells = List<PuzzleCell>.from(state!.cells);
    updatedCells[cellIndex] = PuzzleCell(
      letter: cell.letter,
      numberCode: cell.numberCode,
      position: cell.position,
      revealedLetter: cell.letter,
    );

    state = state!.copyWith(
      cells: updatedCells,
      hintsRemaining: state!.hintsRemaining - 1,
      clearSelection: true,
    );

    // Check if game is complete
    if (state!.isGameComplete) {
      state = state!.copyWith(isCompleted: true, isWon: true);
    }
  }

  /// Get reward calculation
  ({int xp, int coins}) getReward() {
    if (state == null) return (xp: 0, coins: 0);
    return _validateGuess.calculateReward(state!);
  }

  /// End the current game
  void endGame() {
    state = null;
  }
}
