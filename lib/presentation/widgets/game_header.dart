import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

/// Game header widget showing lives, mistakes, level, and hints
class GameHeader extends StatelessWidget {
  /// Number of mistakes made
  final int mistakes;

  /// Maximum mistakes allowed
  final int maxMistakes;

  /// Current level info
  final String levelInfo;

  /// Hints remaining
  final int hintsRemaining;

  /// Current coins
  final int coins;

  /// Whether hint mode is active
  final bool isHintMode;

  /// Callback when hint button pressed
  final VoidCallback? onHintPressed;

  /// Callback when back button pressed
  final VoidCallback? onBackPressed;

  const GameHeader({
    super.key,
    required this.mistakes,
    this.maxMistakes = GameConfig.maxMistakes,
    required this.levelInfo,
    required this.hintsRemaining,
    required this.coins,
    this.isHintMode = false,
    this.onHintPressed,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Back button
            IconButton(
              onPressed: onBackPressed,
              icon: const Icon(Icons.arrow_back_ios_new),
              iconSize: 20,
            ),

            // Lives/Hearts
            _buildLives(),

            const Spacer(),

            // Level info
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                levelInfo,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),

            const Spacer(),

            // Coin display
            _buildCoinDisplay(),

            const SizedBox(width: 8),

            // Hint button
            _buildHintButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLives() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Filled hearts (remaining lives)
        ...List.generate(
          maxMistakes - mistakes,
          (_) => Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(Icons.favorite, color: AppColors.heart, size: 20),
          ),
        ),
        // Empty hearts (lost lives)
        ...List.generate(
          mistakes,
          (_) => Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(
              Icons.favorite_border,
              color: AppColors.heartEmpty,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoinDisplay() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.monetization_on, color: AppColors.warning, size: 18),
        const SizedBox(width: 4),
        Text(
          '$coins',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildHintButton() {
    final hasHints = hintsRemaining > 0;

    return Material(
      color: isHintMode
          ? AppColors.warning
          : hasHints
          ? AppColors.warning.withValues(alpha: 0.15)
          : AppColors.textHint.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onHintPressed,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: isHintMode
                    ? Colors.white
                    : hasHints
                    ? AppColors.warning
                    : AppColors.textHint,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                '$hintsRemaining',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isHintMode
                      ? Colors.white
                      : hasHints
                      ? AppColors.warning
                      : AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
