import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/user_progress_model.dart';
import '../providers/user_provider.dart';

/// Shop screen for purchasing tickets, coins, and hints
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProgress = ref.watch(userProgressProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Toko'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Balance
            _buildBalanceCard(userProgress),
            const SizedBox(height: 24),

            // Tickets Section
            _buildSectionTitle('🎫 Tiket'),
            const SizedBox(height: 12),
            _buildTicketItems(context, ref),
            const SizedBox(height: 24),

            // Hints Section
            _buildSectionTitle('💡 Petunjuk'),
            const SizedBox(height: 12),
            _buildHintItems(context, ref),
            const SizedBox(height: 24),

            // Coins Section
            _buildSectionTitle('🪙 Koin'),
            const SizedBox(height: 12),
            _buildCoinItems(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(UserProgress userProgress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBalanceItem(
            Icons.local_activity,
            '${userProgress.tickets}',
            'Tiket',
          ),
          _buildBalanceItem(Icons.lightbulb, '${userProgress.hints}', 'Hints'),
          _buildBalanceItem(
            Icons.monetization_on,
            '${userProgress.coins}',
            'Koin',
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildTicketItems(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ShopItem(
          icon: Icons.local_activity,
          iconColor: AppColors.primary,
          title: '1 Tiket',
          subtitle: 'Mainkan 1 level',
          price: '50 Koin',
          priceIcon: Icons.monetization_on,
          onBuy: () => _buyTicketWithCoins(context, ref, 1, 50),
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.local_activity,
          iconColor: AppColors.primary,
          title: '3 Tiket',
          subtitle: 'Mainkan 3 level',
          price: '120 Koin',
          priceIcon: Icons.monetization_on,
          badgeText: 'HEMAT 20%',
          onBuy: () => _buyTicketWithCoins(context, ref, 3, 120),
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.local_activity,
          iconColor: AppColors.primary,
          title: '1 Tiket',
          subtitle: 'Tonton iklan',
          price: 'Gratis',
          priceIcon: Icons.play_circle_outline,
          isAd: true,
          onBuy: null, // Hardcoded - ads not implemented
        ),
      ],
    );
  }

  Widget _buildHintItems(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ShopItem(
          icon: Icons.lightbulb,
          iconColor: AppColors.warning,
          title: '1 Petunjuk',
          subtitle: 'Buka 1 huruf',
          price: '30 Koin',
          priceIcon: Icons.monetization_on,
          onBuy: () => _buyHintWithCoins(context, ref, 1, 30),
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.lightbulb,
          iconColor: AppColors.warning,
          title: '5 Petunjuk',
          subtitle: 'Buka 5 huruf',
          price: '120 Koin',
          priceIcon: Icons.monetization_on,
          badgeText: 'HEMAT 20%',
          onBuy: () => _buyHintWithCoins(context, ref, 5, 120),
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.lightbulb,
          iconColor: AppColors.warning,
          title: '1 Petunjuk',
          subtitle: 'Tonton iklan',
          price: 'Gratis',
          priceIcon: Icons.play_circle_outline,
          isAd: true,
          onBuy: null, // Hardcoded - ads not implemented
        ),
      ],
    );
  }

  Widget _buildCoinItems(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ShopItem(
          icon: Icons.monetization_on,
          iconColor: AppColors.warning,
          title: '100 Koin',
          subtitle: 'Paket kecil',
          price: 'Rp 5.000',
          priceIcon: Icons.payment,
          isPremium: true,
          onBuy: null, // Hardcoded - IAP not implemented
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.monetization_on,
          iconColor: AppColors.warning,
          title: '500 Koin',
          subtitle: 'Paket besar',
          price: 'Rp 20.000',
          priceIcon: Icons.payment,
          badgeText: 'POPULER',
          isPremium: true,
          onBuy: null, // Hardcoded - IAP not implemented
        ),
        const SizedBox(height: 8),
        _ShopItem(
          icon: Icons.monetization_on,
          iconColor: AppColors.warning,
          title: '50 Koin',
          subtitle: 'Tonton iklan',
          price: 'Gratis',
          priceIcon: Icons.play_circle_outline,
          isAd: true,
          onBuy: null, // Hardcoded - ads not implemented
        ),
      ],
    );
  }

  void _buyTicketWithCoins(
    BuildContext context,
    WidgetRef ref,
    int tickets,
    int cost,
  ) async {
    final userProgress = ref.read(userProgressProvider);

    if (userProgress.coins < cost) {
      _showInsufficientCoinsDialog(context);
      return;
    }

    if (userProgress.tickets >= GameConfig.maxTickets) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tiket sudah penuh!')));
      return;
    }

    await ref.read(userProgressProvider.notifier).buyTickets(tickets, cost);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil membeli $tickets tiket!')),
      );
    }
  }

  void _buyHintWithCoins(
    BuildContext context,
    WidgetRef ref,
    int hints,
    int cost,
  ) async {
    final userProgress = ref.read(userProgressProvider);

    if (userProgress.coins < cost) {
      _showInsufficientCoinsDialog(context);
      return;
    }

    await ref.read(userProgressProvider.notifier).buyHints(hints, cost);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil membeli $hints petunjuk!')),
      );
    }
  }

  void _showInsufficientCoinsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Koin Tidak Cukup'),
        content: const Text(
          'Kamu tidak memiliki cukup koin. Beli koin atau tonton iklan untuk mendapatkan koin gratis.',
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
}

class _ShopItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String price;
  final IconData priceIcon;
  final String? badgeText;
  final bool isAd;
  final bool isPremium;
  final VoidCallback? onBuy;

  const _ShopItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.priceIcon,
    this.badgeText,
    this.isAd = false,
    this.isPremium = false,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onBuy == null;

    return Opacity(
      opacity: isDisabled ? 0.6 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: badgeText != null
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 12),

            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badgeText!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Price Button
            ElevatedButton(
              onPressed: onBuy,
              style: ElevatedButton.styleFrom(
                backgroundColor: isAd
                    ? AppColors.correct
                    : isPremium
                    ? AppColors.warning
                    : AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(priceIcon, size: 16),
                  const SizedBox(width: 4),
                  Text(price, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
