import 'dart:convert';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_progress_model.dart';

/// Repository for user progress persistence using Hive
class UserProgressRepository {
  static const _progressKey = 'progress';

  Box get _box => Hive.box(HiveBoxes.userProgress);

  /// Get current user progress
  UserProgress getProgress() {
    final data = _box.get(_progressKey);
    if (data == null) {
      final initial = UserProgress.initial();
      saveProgress(initial);
      return initial;
    }

    try {
      final jsonMap = json.decode(data as String) as Map<String, dynamic>;
      return UserProgress.fromJson(jsonMap);
    } catch (e) {
      final initial = UserProgress.initial();
      saveProgress(initial);
      return initial;
    }
  }

  /// Save user progress
  Future<void> saveProgress(UserProgress progress) async {
    final jsonString = json.encode(progress.toJson());
    await _box.put(_progressKey, jsonString);
  }

  /// Add XP and coins after completing a level
  Future<UserProgress> addReward({
    required int xp,
    required int coins,
    required String quoteId,
  }) async {
    final current = getProgress();
    final updated = current.copyWith(
      totalXp: current.totalXp + xp,
      coins: current.coins + coins,
      completedQuoteIds: [...current.completedQuoteIds, quoteId],
      gamesPlayed: current.gamesPlayed + 1,
    );
    await saveProgress(updated);
    return updated;
  }

  /// Use a ticket to play
  Future<UserProgress?> useTicket() async {
    final current = getProgress();
    if (current.tickets <= 0) return null;

    final updated = current.copyWith(tickets: current.tickets - 1);
    await saveProgress(updated);
    return updated;
  }

  /// Regenerate tickets based on time passed
  Future<UserProgress> regenerateTickets() async {
    final current = getProgress();
    if (current.tickets >= GameConfig.maxTickets) {
      return current;
    }

    final now = DateTime.now();
    final minutesPassed = now.difference(current.lastTicketTime).inMinutes;
    final ticketsToAdd = minutesPassed ~/ GameConfig.ticketRegenMinutes;

    if (ticketsToAdd <= 0) return current;

    final newTickets = (current.tickets + ticketsToAdd).clamp(
      0,
      GameConfig.maxTickets,
    );

    final updated = current.copyWith(tickets: newTickets, lastTicketTime: now);
    await saveProgress(updated);
    return updated;
  }

  /// Spend coins for hints
  Future<UserProgress?> spendCoins(int amount) async {
    final current = getProgress();
    if (current.coins < amount) return null;

    final updated = current.copyWith(
      coins: current.coins - amount,
      totalHintsUsed: current.totalHintsUsed + 1,
    );
    await saveProgress(updated);
    return updated;
  }

  /// Add coins (from watching ads, etc)
  Future<UserProgress> addCoins(int amount) async {
    final current = getProgress();
    final updated = current.copyWith(coins: current.coins + amount);
    await saveProgress(updated);
    return updated;
  }

  /// Record a mistake
  Future<UserProgress> recordMistake() async {
    final current = getProgress();
    final updated = current.copyWith(totalMistakes: current.totalMistakes + 1);
    await saveProgress(updated);
    return updated;
  }

  /// Calculate time until next ticket regeneration
  Duration getTimeUntilNextTicket() {
    final current = getProgress();
    if (current.tickets >= GameConfig.maxTickets) {
      return Duration.zero;
    }

    final now = DateTime.now();
    final elapsed = now.difference(current.lastTicketTime).inMinutes;
    final remaining =
        GameConfig.ticketRegenMinutes -
        (elapsed % GameConfig.ticketRegenMinutes);

    return Duration(minutes: remaining);
  }

  /// Reset all progress (for testing or user request)
  Future<void> resetProgress() async {
    await saveProgress(UserProgress.initial());
  }
}
