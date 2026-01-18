import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';

/// Custom A-Z keyboard for the cryptogram game with animations
class CustomKeyboard extends StatelessWidget {
  /// Callback when a letter is pressed
  final void Function(String letter) onLetterPressed;

  /// Letters that should be disabled (fully revealed)
  final Set<String> disabledLetters;

  /// Whether the keyboard is enabled
  final bool enabled;

  const CustomKeyboard({
    super.key,
    required this.onLetterPressed,
    this.disabledLetters = const {},
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow('QWERTYUIOP'),
            const SizedBox(height: 8),
            _buildRow('ASDFGHJKL'),
            const SizedBox(height: 8),
            _buildRow('ZXCVBNM'),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String letters) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: letters.split('').map((letter) {
        final isDisabled = disabledLetters.contains(letter);
        return _AnimatedKeyboardKey(
          letter: letter,
          onPressed: enabled && !isDisabled
              ? () => onLetterPressed(letter)
              : null,
          isDisabled: isDisabled,
          isKeyboardDisabled: !enabled,
        );
      }).toList(),
    );
  }
}

class _AnimatedKeyboardKey extends StatefulWidget {
  final String letter;
  final VoidCallback? onPressed;
  final bool isDisabled;
  final bool isKeyboardDisabled;

  const _AnimatedKeyboardKey({
    required this.letter,
    required this.onPressed,
    required this.isDisabled,
    required this.isKeyboardDisabled,
  });

  @override
  State<_AnimatedKeyboardKey> createState() => _AnimatedKeyboardKeyState();
}

class _AnimatedKeyboardKeyState extends State<_AnimatedKeyboardKey>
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
      end: 0.85,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInactive = widget.onPressed == null;

    // Different colors for different states
    Color bgColor;
    Color textColor;

    if (widget.isDisabled) {
      // Fully revealed - show as completed
      bgColor = AppColors.correct.withValues(alpha: 0.3);
      textColor = AppColors.correct;
    } else if (widget.isKeyboardDisabled) {
      // No cell selected - grayed out
      bgColor = AppColors.keyboardKeyDisabled;
      textColor = AppColors.textHint;
    } else {
      // Active and available
      bgColor = AppColors.keyboardKey;
      textColor = AppColors.textPrimary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GestureDetector(
        onTapDown: (_) {
          if (!isInactive) _controller.forward();
        },
        onTapUp: (_) {
          if (!isInactive) {
            _controller.reverse();
            HapticFeedback.lightImpact();
            widget.onPressed?.call();
          }
        },
        onTapCancel: () => _controller.reverse(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: widget.isDisabled
                  ? Border.all(color: AppColors.correct, width: 1)
                  : null,
              boxShadow: isInactive
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            alignment: Alignment.center,
            child: Text(
              widget.letter,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
