import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/repositories/user_progress_repository.dart';

/// Provider for user progress repository
final userProgressRepositoryProvider = Provider<UserProgressRepository>((ref) {
  return UserProgressRepository();
});

/// Provider for user progress state
final userProgressProvider =
    StateNotifierProvider<UserProgressNotifier, UserProgress>((ref) {
      final repository = ref.watch(userProgressRepositoryProvider);
      return UserProgressNotifier(repository);
    });

/// Notifier for managing user progress
class UserProgressNotifier extends StateNotifier<UserProgress> {
  final UserProgressRepository _repository;

  UserProgressNotifier(this._repository) : super(_repository.getProgress());

  /// Refresh state from storage
  void refresh() {
    state = _repository.getProgress();
  }

  /// Add reward after completing a level
  Future<void> addReward({
    required int xp,
    required int coins,
    required String quoteId,
  }) async {
    final updated = await _repository.addReward(
      xp: xp,
      coins: coins,
      quoteId: quoteId,
    );
    state = updated;
  }

  /// Complete level and advance to next
  Future<void> completeLevel({
    required int xp,
    required int coins,
    required String quoteId,
  }) async {
    final current = _repository.getProgress();
    final updated = current.copyWith(
      totalXp: current.totalXp + xp,
      coins: current.coins + coins,
      completedQuoteIds: [...current.completedQuoteIds, quoteId],
      gamesPlayed: current.gamesPlayed + 1,
      currentLevel: current.currentLevel + 1, // Advance level
    );
    await _repository.saveProgress(updated);
    state = updated;
  }

  /// Spend coins for hints
  Future<bool> spendCoins(int amount) async {
    final updated = await _repository.spendCoins(amount);
    if (updated != null) {
      state = updated;
      return true;
    }
    return false;
  }

  /// Add coins (from ads, etc)
  Future<void> addCoins(int amount) async {
    final updated = await _repository.addCoins(amount);
    state = updated;
  }

  /// Use a ticket to play
  Future<bool> useTicket() async {
    final updated = await _repository.useTicket();
    if (updated != null) {
      state = updated;
      return true;
    }
    return false;
  }

  /// Regenerate tickets based on time
  Future<void> regenerateTickets() async {
    final updated = await _repository.regenerateTickets();
    state = updated;
  }

  /// Buy tickets with coins
  Future<void> buyTickets(int tickets, int cost) async {
    final current = _repository.getProgress();
    if (current.coins < cost) return;

    final newTickets = (current.tickets + tickets).clamp(
      0,
      GameConfig.maxTickets,
    );
    final updated = current.copyWith(
      tickets: newTickets,
      coins: current.coins - cost,
    );
    await _repository.saveProgress(updated);
    state = updated;
  }

  /// Buy hints with coins
  Future<void> buyHints(int hints, int cost) async {
    final current = _repository.getProgress();
    if (current.coins < cost) return;

    final updated = current.copyWith(
      hints: current.hints + hints,
      coins: current.coins - cost,
    );
    await _repository.saveProgress(updated);
    state = updated;
  }

  /// Use a hint from inventory
  Future<bool> useHint() async {
    final current = _repository.getProgress();
    if (current.hints <= 0) return false;

    final updated = current.copyWith(
      hints: current.hints - 1,
      totalHintsUsed: current.totalHintsUsed + 1,
    );
    await _repository.saveProgress(updated);
    state = updated;
    return true;
  }

  /// Complete daily challenge
  Future<void> completeDailyChallenge({
    required int xp,
    required int coins,
  }) async {
    final current = _repository.getProgress();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);

    // Check if streak continues
    final newStreak = current.lastDailyChallengeDate == yesterday
        ? current.dailyStreak + 1
        : 1;

    // Bonus for streak
    final streakBonus = (newStreak >= 7)
        ? 50
        : (newStreak >= 3)
        ? 20
        : 0;

    final updated = current.copyWith(
      totalXp: current.totalXp + xp,
      coins: current.coins + coins + streakBonus,
      lastDailyChallengeDate: today,
      dailyStreak: newStreak,
      gamesPlayed: current.gamesPlayed + 1,
    );
    await _repository.saveProgress(updated);
    state = updated;
  }

  /// Reset progress (for testing)
  Future<void> resetProgress() async {
    await _repository.resetProgress();
    state = _repository.getProgress();
  }
}

/// Provider for ticket timer
final ticketTimerProvider =
    StateNotifierProvider<TicketTimerNotifier, Duration>((ref) {
      final repository = ref.watch(userProgressRepositoryProvider);
      final progressNotifier = ref.watch(userProgressProvider.notifier);
      return TicketTimerNotifier(repository, progressNotifier);
    });

/// Notifier for managing ticket regeneration timer
class TicketTimerNotifier extends StateNotifier<Duration> {
  final UserProgressRepository _repository;
  final UserProgressNotifier _progressNotifier;
  Timer? _timer;

  TicketTimerNotifier(this._repository, this._progressNotifier)
    : super(Duration.zero) {
    _startTimer();
  }

  void _startTimer() {
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateTime();
    });
  }

  void _updateTime() {
    final progress = _repository.getProgress();

    if (progress.tickets >= GameConfig.maxTickets) {
      state = Duration.zero;
      return;
    }

    final now = DateTime.now();
    final elapsed = now.difference(progress.lastTicketTime);
    final regenSeconds = GameConfig.ticketRegenMinutes * 60;
    final elapsedInCycle = elapsed.inSeconds % regenSeconds;
    final remainingSeconds = regenSeconds - elapsedInCycle;

    state = Duration(seconds: remainingSeconds);

    // Check if we need to regenerate
    if (elapsed.inMinutes >= GameConfig.ticketRegenMinutes) {
      _progressNotifier.regenerateTickets();
    }
  }

  /// Format remaining time as mm:ss
  String get formattedTime {
    final progress = _repository.getProgress();
    if (progress.tickets >= GameConfig.maxTickets) {
      return 'Penuh';
    }

    final minutes = state.inMinutes;
    final seconds = state.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
