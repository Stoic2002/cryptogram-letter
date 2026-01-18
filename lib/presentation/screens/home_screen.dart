import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import 'game_screen.dart';
import 'shop_screen.dart';

/// Home screen with Start button, daily challenge, and level display
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProgress = ref.watch(userProgressProvider);
    ref.watch(ticketTimerProvider);
    final timerNotifier = ref.read(ticketTimerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // App Header
              _buildHeader(context),
              const SizedBox(height: 24),

              // Stats Row (Tickets, Hints, Coins, XP)
              _buildStatsRow(context, ref, userProgress, timerNotifier),
              const SizedBox(height: 24),

              // Level Display
              _buildLevelDisplay(context, userProgress.currentLevel),
              const SizedBox(height: 24),

              // Game Modes
              Expanded(child: _buildGameModes(context, ref, userProgress)),

              // Footer
              _buildFooter(context, userProgress),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // App Icon
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text('🔐', style: TextStyle(fontSize: 28)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cryptogram',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Asah Otak dengan Kata',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        // Shop button
        IconButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const ShopScreen()));
          },
          icon: Icon(Icons.storefront, color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    WidgetRef ref,
    userProgress,
    TicketTimerNotifier timerNotifier,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.local_activity,
            value: '${userProgress.tickets}',
            label: timerNotifier.formattedTime,
            color: AppColors.primary,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const ShopScreen())),
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.lightbulb,
            value: '${userProgress.hints}',
            label: 'Hint',
            color: AppColors.warning,
            onTap: () => _showBuyHintsDialog(context, ref),
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.monetization_on,
            value: '${userProgress.coins}',
            label: 'Koin',
            color: AppColors.warning,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const ShopScreen())),
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.star,
            value: '${userProgress.totalXp}',
            label: 'XP',
            color: AppColors.correct,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.textHint.withValues(alpha: 0.3),
    );
  }

  Widget _buildLevelDisplay(BuildContext context, int currentLevel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'LEVEL',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 2,
            ),
          ),
          Text(
            '$currentLevel',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameModes(BuildContext context, WidgetRef ref, userProgress) {
    return Column(
      children: [
        // Daily Challenge
        _buildGameModeCard(
          context: context,
          icon: Icons.today,
          title: 'Tantangan Harian',
          subtitle: userProgress.isDailyChallengeAvailable
              ? 'Selesaikan untuk bonus ${userProgress.dailyStreak > 0 ? "(🔥 ${userProgress.dailyStreak} hari)" : ""}'
              : 'Selesai hari ini! ✅',
          color: AppColors.correct,
          isAvailable: userProgress.isDailyChallengeAvailable,
          onTap: userProgress.isDailyChallengeAvailable
              ? () => _startDailyChallenge(context, ref)
              : null,
        ),
        const SizedBox(height: 12),

        // Main Play Button
        _buildGameModeCard(
          context: context,
          icon: Icons.play_arrow_rounded,
          title: 'Mulai Level ${userProgress.currentLevel}',
          subtitle: userProgress.tickets > 0
              ? 'Kamu memiliki ${userProgress.tickets} tiket'
              : 'Tunggu tiket regenerasi',
          color: AppColors.primary,
          isAvailable: userProgress.tickets > 0,
          isPrimary: true,
          onTap: userProgress.tickets > 0
              ? () => _startGame(context, ref)
              : null,
        ),
      ],
    );
  }

  Widget _buildGameModeCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isAvailable,
    bool isPrimary = false,
    VoidCallback? onTap,
  }) {
    return Opacity(
      opacity: isAvailable ? 1.0 : 0.5,
      child: Material(
        color: isPrimary ? color : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        elevation: isPrimary ? 4 : 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: isPrimary
                  ? null
                  : Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? Colors.white.withValues(alpha: 0.2)
                        : color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isPrimary ? Colors.white : color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isPrimary
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: isPrimary
                              ? Colors.white.withValues(alpha: 0.8)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isPrimary ? Colors.white : color,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, userProgress) {
    return Column(
      children: [
        Text(
          '${userProgress.gamesPlayed} permainan dimainkan',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.settings_outlined,
                color: AppColors.textSecondary,
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.leaderboard_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showBuyHintsDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '💡 Beli Petunjuk',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Buy with coins
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.monetization_on, color: AppColors.warning),
              ),
              title: const Text('1 Petunjuk'),
              subtitle: const Text('30 Koin'),
              trailing: ElevatedButton(
                onPressed: () async {
                  await ref.read(userProgressProvider.notifier).buyHints(1, 30);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Berhasil membeli 1 petunjuk!'),
                      ),
                    );
                  }
                },
                child: const Text('Beli'),
              ),
            ),

            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.monetization_on, color: AppColors.warning),
              ),
              title: const Text('5 Petunjuk'),
              subtitle: const Text('120 Koin (Hemat 20%)'),
              trailing: ElevatedButton(
                onPressed: () async {
                  await ref
                      .read(userProgressProvider.notifier)
                      .buyHints(5, 120);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Berhasil membeli 5 petunjuk!'),
                      ),
                    );
                  }
                },
                child: const Text('Beli'),
              ),
            ),

            // Watch ad (hardcoded)
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.correct.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.play_circle_outline,
                  color: AppColors.correct,
                ),
              ),
              title: const Text('1 Petunjuk'),
              subtitle: const Text('Tonton Iklan'),
              trailing: ElevatedButton(
                onPressed: null, // Hardcoded - ads not implemented
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.correct,
                ),
                child: const Text('Gratis'),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _startGame(BuildContext context, WidgetRef ref) async {
    final userProgress = ref.read(userProgressProvider);
    final repository = ref.read(quoteRepositoryProvider);

    final quotes = await repository.loadQuotes();
    final levelIndex = (userProgress.currentLevel - 1) % quotes.length;
    final quote = quotes[levelIndex];

    await ref.read(userProgressProvider.notifier).useTicket();

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              GameScreen(quote: quote, level: userProgress.currentLevel),
        ),
      );
    }
  }

  void _startDailyChallenge(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(quoteRepositoryProvider);

    final quotes = await repository.loadQuotes();
    // Pick a random quote for daily challenge
    final today = DateTime.now().day;
    final quote = quotes[today % quotes.length];

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => GameScreen(
            quote: quote,
            level: 0, // Special level for daily challenge
            isDailyChallenge: true,
          ),
        ),
      );
    }
  }
}
