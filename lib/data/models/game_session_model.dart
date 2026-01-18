import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';
import 'quote_model.dart';

/// Represents a single cell in the cryptogram puzzle
class PuzzleCell {
  final String letter; // The correct letter
  final int numberCode; // The number shown below
  final int position; // Position in the quote
  final bool isPunctuation;
  String? revealedLetter; // What user has filled in

  PuzzleCell({
    required this.letter,
    required this.numberCode,
    required this.position,
    this.isPunctuation = false,
    this.revealedLetter,
  });

  bool get isRevealed => revealedLetter != null;
  bool get isCorrect => revealedLetter == letter;

  PuzzleCell copyWith({String? revealedLetter}) {
    return PuzzleCell(
      letter: letter,
      numberCode: numberCode,
      position: position,
      isPunctuation: isPunctuation,
      revealedLetter: revealedLetter ?? this.revealedLetter,
    );
  }
}

/// Current game session state
class GameSession extends Equatable {
  /// The quote being played
  final Quote quote;

  /// Mapping of letters to numbers (A→3, B→17, etc)
  final Map<String, int> letterToNumber;

  /// All cells in the puzzle (including punctuation)
  final List<PuzzleCell> cells;

  /// Currently selected cell index
  final int? selectedCellIndex;

  /// Number of mistakes made in this session
  final int mistakes;

  /// Maximum mistakes allowed
  final int maxMistakes;

  /// Hints remaining for this level
  final int hintsRemaining;

  /// Whether the game is completed
  final bool isCompleted;

  /// Whether the game is won
  final bool isWon;

  const GameSession({
    required this.quote,
    required this.letterToNumber,
    required this.cells,
    this.selectedCellIndex,
    this.mistakes = 0,
    this.maxMistakes = GameConfig.maxMistakes,
    this.hintsRemaining = HintConfig.maxHintsPerLevel,
    this.isCompleted = false,
    this.isWon = false,
  });

  /// Get the reverse mapping (number to letter)
  Map<int, String> get numberToLetter {
    return letterToNumber.map((key, value) => MapEntry(value, key));
  }

  /// Get currently selected cell
  PuzzleCell? get selectedCell {
    if (selectedCellIndex == null) return null;
    if (selectedCellIndex! >= cells.length) return null;
    return cells[selectedCellIndex!];
  }

  /// Check if all instances of a number code are revealed
  bool isNumberFullyRevealed(int numberCode) {
    final cellsWithNumber = cells.where(
      (c) => !c.isPunctuation && c.numberCode == numberCode,
    );
    return cellsWithNumber.every((c) => c.isRevealed);
  }

  /// Get all unique letters that need to be guessed
  Set<String> get uniqueLetters {
    return quote.text
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('')
        .toSet();
  }

  /// Count how many cells have been revealed
  int get revealedCount {
    return cells.where((c) => !c.isPunctuation && c.isRevealed).length;
  }

  /// Count total letter cells
  int get totalLetterCells {
    return cells.where((c) => !c.isPunctuation).length;
  }

  /// Check if game is complete (all cells filled correctly)
  bool get isGameComplete {
    return cells
        .where((c) => !c.isPunctuation)
        .every((c) => c.isRevealed && c.isCorrect);
  }

  /// Get letters that are fully revealed (all instances)
  Set<String> get fullyRevealedLetters {
    final result = <String>{};
    for (final entry in letterToNumber.entries) {
      if (isNumberFullyRevealed(entry.value)) {
        result.add(entry.key);
      }
    }
    return result;
  }

  /// Create copy with updated values
  GameSession copyWith({
    Quote? quote,
    Map<String, int>? letterToNumber,
    List<PuzzleCell>? cells,
    int? selectedCellIndex,
    bool clearSelection = false,
    int? mistakes,
    int? maxMistakes,
    int? hintsRemaining,
    bool? isCompleted,
    bool? isWon,
  }) {
    return GameSession(
      quote: quote ?? this.quote,
      letterToNumber: letterToNumber ?? this.letterToNumber,
      cells: cells ?? this.cells,
      selectedCellIndex: clearSelection
          ? null
          : (selectedCellIndex ?? this.selectedCellIndex),
      mistakes: mistakes ?? this.mistakes,
      maxMistakes: maxMistakes ?? this.maxMistakes,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      isCompleted: isCompleted ?? this.isCompleted,
      isWon: isWon ?? this.isWon,
    );
  }

  @override
  List<Object?> get props => [
    quote,
    letterToNumber,
    cells,
    selectedCellIndex,
    mistakes,
    maxMistakes,
    hintsRemaining,
    isCompleted,
    isWon,
  ];
}
