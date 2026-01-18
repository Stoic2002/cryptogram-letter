import 'dart:math';
import '../../data/models/quote_model.dart';
import '../../data/models/game_session_model.dart';

/// Use case for generating cryptogram puzzles
class GeneratePuzzle {
  final Random _random = Random();

  /// Generate a new game session from a quote with starting hints
  GameSession call(Quote quote) {
    final letterMapping = _generateLetterMapping(quote.text);
    final cells = _generateCells(quote.text, letterMapping);

    // Create initial session
    var session = GameSession(
      quote: quote,
      letterToNumber: letterMapping,
      cells: cells,
    );

    // Reveal some cells at the start based on difficulty
    final hintsToReveal = _calculateStartingHints(
      quote.difficulty,
      session.uniqueLetters.length,
    );
    session = _revealStartingCells(session, hintsToReveal);

    return session;
  }

  /// Generate cells for the puzzle
  List<PuzzleCell> _generateCells(String text, Map<String, int> letterMapping) {
    final cells = <PuzzleCell>[];

    for (var i = 0; i < text.length; i++) {
      final char = text[i].toUpperCase();

      if (RegExp(r'[A-Z]').hasMatch(char)) {
        cells.add(
          PuzzleCell(
            letter: char,
            numberCode: letterMapping[char]!,
            position: i,
            isPunctuation: false,
          ),
        );
      } else {
        // Punctuation or space
        cells.add(
          PuzzleCell(
            letter: char,
            numberCode: 0,
            position: i,
            isPunctuation: true,
            revealedLetter: char,
          ),
        );
      }
    }

    return cells;
  }

  /// Calculate how many cells to reveal at start based on difficulty
  int _calculateStartingHints(int difficulty, int totalUniqueLetters) {
    // For easier levels, reveal more cells (not letters, but cells)
    final percentage = switch (difficulty) {
      1 => 0.35,
      2 => 0.25,
      3 => 0.15,
      _ => 0.25,
    };

    return (totalUniqueLetters * percentage).ceil().clamp(2, 5);
  }

  /// Reveal starting cells randomly (reveal some instances of some letters)
  GameSession _revealStartingCells(GameSession session, int count) {
    final letterCells = session.cells
        .where((c) => !c.isPunctuation && !c.isRevealed)
        .toList();

    if (letterCells.isEmpty) return session;

    // Pick random letters to reveal one instance of each
    final lettersToReveal = session.uniqueLetters.toList()..shuffle(_random);
    final updatedCells = List<PuzzleCell>.from(session.cells);

    var revealed = 0;
    for (final letter in lettersToReveal) {
      if (revealed >= count) break;

      // Find cells with this letter that are not revealed
      final candidateCells = session.cells
          .where((c) => !c.isPunctuation && c.letter == letter && !c.isRevealed)
          .toList();

      if (candidateCells.isNotEmpty) {
        // Reveal just one random cell with this letter
        final cell = candidateCells[_random.nextInt(candidateCells.length)];
        final index = session.cells.indexOf(cell);
        updatedCells[index] = PuzzleCell(
          letter: cell.letter,
          numberCode: cell.numberCode,
          position: cell.position,
          revealedLetter: cell.letter,
        );
        revealed++;
      }
    }

    return session.copyWith(cells: updatedCells);
  }

  /// Generate unique letter-to-number mapping
  Map<String, int> _generateLetterMapping(String text) {
    final uniqueLetters = text
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('')
        .toSet()
        .toList();

    final numbers = List.generate(26, (i) => i + 1)..shuffle(_random);

    final mapping = <String, int>{};
    for (var i = 0; i < uniqueLetters.length; i++) {
      mapping[uniqueLetters[i]] = numbers[i];
    }

    return mapping;
  }
}
