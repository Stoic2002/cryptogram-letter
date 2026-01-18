import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/game_session_model.dart';

/// Game board widget displaying the cryptogram puzzle with letter holders
class GameBoard extends StatelessWidget {
  /// Current game session
  final GameSession session;

  /// Whether hint mode is active
  final bool isHintMode;

  /// Callback when a cell is tapped
  final void Function(int cellIndex) onCellTapped;

  const GameBoard({
    super.key,
    required this.session,
    this.isHintMode = false,
    required this.onCellTapped,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: _buildQuoteWithWrap(context),
    );
  }

  Widget _buildQuoteWithWrap(BuildContext context) {
    // Group cells by words
    final words = <List<int>>[];
    var currentWord = <int>[];

    for (var i = 0; i < session.cells.length; i++) {
      final cell = session.cells[i];
      if (cell.letter == ' ') {
        if (currentWord.isNotEmpty) {
          words.add(currentWord);
          currentWord = [];
        }
      } else {
        currentWord.add(i);
      }
    }
    if (currentWord.isNotEmpty) {
      words.add(currentWord);
    }

    return Wrap(
      spacing: 10,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: words
          .map((wordIndices) => _buildWord(context, wordIndices))
          .toList(),
    );
  }

  Widget _buildWord(BuildContext context, List<int> cellIndices) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: cellIndices.map((index) {
        final cell = session.cells[index];
        if (cell.isPunctuation && cell.letter != ' ') {
          return _buildPunctuationCell(context, cell.letter);
        } else if (!cell.isPunctuation) {
          return _LetterCell(
            cell: cell,
            cellIndex: index,
            isSelected: session.selectedCellIndex == index,
            isHintMode: isHintMode,
            isNumberHidden: session.isNumberFullyRevealed(cell.numberCode),
            onTap: () => onCellTapped(index),
          );
        }
        return const SizedBox();
      }).toList(),
    );
  }

  Widget _buildPunctuationCell(BuildContext context, String char) {
    return Container(
      width: 10,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 32,
            alignment: Alignment.bottomCenter,
            child: Text(
              char,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

/// Animated letter cell with holder placeholder
class _LetterCell extends StatefulWidget {
  final PuzzleCell cell;
  final int cellIndex;
  final bool isSelected;
  final bool isHintMode;
  final bool isNumberHidden;
  final VoidCallback onTap;

  const _LetterCell({
    required this.cell,
    required this.cellIndex,
    required this.isSelected,
    required this.isHintMode,
    required this.isNumberHidden,
    required this.onTap,
  });

  @override
  State<_LetterCell> createState() => _LetterCellState();
}

class _LetterCellState extends State<_LetterCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.92,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    final isRevealed = cell.isRevealed;
    final isSelected = widget.isSelected;
    final canTap = !isRevealed || widget.isHintMode;

    // Determine cell color
    Color cellColor;
    Color borderColor;
    if (widget.isHintMode && !isRevealed) {
      cellColor = AppColors.warning.withValues(alpha: 0.2);
      borderColor = AppColors.warning;
    } else if (isSelected) {
      cellColor = AppColors.cellSelected;
      borderColor = AppColors.cellSelected;
    } else if (isRevealed) {
      cellColor = AppColors.cellFilled;
      borderColor = AppColors.cellFilled;
    } else {
      cellColor = AppColors.cellEmpty;
      borderColor = AppColors.textHint;
    }

    return GestureDetector(
      onTapDown: canTap ? (_) => _controller.forward() : null,
      onTapUp: canTap
          ? (_) {
              _controller.reverse();
              widget.onTap();
            }
          : null,
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          width: 26,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Letter holder box
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 26,
                height: 32,
                decoration: BoxDecoration(
                  color: cellColor,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: borderColor,
                    width: isSelected || widget.isHintMode ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.cellSelected.withValues(
                              alpha: 0.4,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isRevealed
                      ? Text(
                          cell.revealedLetter!,
                          key: ValueKey('revealed_${widget.cellIndex}'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '_',
                          key: ValueKey('empty_${widget.cellIndex}'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: widget.isHintMode
                                ? AppColors.warning
                                : isSelected
                                ? Colors.white
                                : AppColors.textHint,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 2),
              // Number hint - hide when all instances are revealed
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: widget.isNumberHidden ? 0.0 : 1.0,
                child: Text(
                  cell.numberCode.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.cellSelected
                        : widget.isHintMode && !isRevealed
                        ? AppColors.warning
                        : AppColors.cellNumber,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
