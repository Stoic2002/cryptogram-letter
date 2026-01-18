import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

/// User progress data stored locally
class UserProgress extends Equatable {
  /// Current level (1-based index)
  final int currentLevel;

  /// Total experience points earned
  final int totalXp;

  /// Coins available for hints
  final int coins;

  /// Available tickets (energy)
  final int tickets;

  /// Available hints inventory
  final int hints;

  /// Last time a ticket was regenerated
  final DateTime lastTicketTime;

  /// Last date daily challenge was completed (YYYY-MM-DD)
  final String? lastDailyChallengeDate;

  /// Streak of consecutive daily challenges
  final int dailyStreak;

  /// IDs of completed quotes
  final List<String> completedQuoteIds;

  /// Total hints used across all games
  final int totalHintsUsed;

  /// Total games played
  final int gamesPlayed;

  /// Total mistakes made across all games
  final int totalMistakes;

  const UserProgress({
    this.currentLevel = 1,
    this.totalXp = 0,
    this.coins = GameConfig.initialCoins,
    this.tickets = GameConfig.initialTickets,
    this.hints = 3, // Start with 3 free hints
    required this.lastTicketTime,
    this.lastDailyChallengeDate,
    this.dailyStreak = 0,
    this.completedQuoteIds = const [],
    this.totalHintsUsed = 0,
    this.gamesPlayed = 0,
    this.totalMistakes = 0,
  });

  /// Create initial progress for new user
  factory UserProgress.initial() {
    return UserProgress(lastTicketTime: DateTime.now());
  }

  /// Check if daily challenge is available today
  bool get isDailyChallengeAvailable {
    if (lastDailyChallengeDate == null) return true;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return lastDailyChallengeDate != today;
  }

  /// Create from JSON map (Hive storage)
  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      currentLevel: json['currentLevel'] as int? ?? 1,
      totalXp: json['totalXp'] as int? ?? 0,
      coins: json['coins'] as int? ?? GameConfig.initialCoins,
      tickets: json['tickets'] as int? ?? GameConfig.initialTickets,
      hints: json['hints'] as int? ?? 3,
      lastTicketTime: DateTime.parse(json['lastTicketTime'] as String),
      lastDailyChallengeDate: json['lastDailyChallengeDate'] as String?,
      dailyStreak: json['dailyStreak'] as int? ?? 0,
      completedQuoteIds:
          (json['completedQuoteIds'] as List<dynamic>?)?.cast<String>() ?? [],
      totalHintsUsed: json['totalHintsUsed'] as int? ?? 0,
      gamesPlayed: json['gamesPlayed'] as int? ?? 0,
      totalMistakes: json['totalMistakes'] as int? ?? 0,
    );
  }

  /// Convert to JSON map for storage
  Map<String, dynamic> toJson() {
    return {
      'currentLevel': currentLevel,
      'totalXp': totalXp,
      'coins': coins,
      'tickets': tickets,
      'hints': hints,
      'lastTicketTime': lastTicketTime.toIso8601String(),
      'lastDailyChallengeDate': lastDailyChallengeDate,
      'dailyStreak': dailyStreak,
      'completedQuoteIds': completedQuoteIds,
      'totalHintsUsed': totalHintsUsed,
      'gamesPlayed': gamesPlayed,
      'totalMistakes': totalMistakes,
    };
  }

  /// Create copy with updated values
  UserProgress copyWith({
    int? currentLevel,
    int? totalXp,
    int? coins,
    int? tickets,
    int? hints,
    DateTime? lastTicketTime,
    String? lastDailyChallengeDate,
    int? dailyStreak,
    List<String>? completedQuoteIds,
    int? totalHintsUsed,
    int? gamesPlayed,
    int? totalMistakes,
  }) {
    return UserProgress(
      currentLevel: currentLevel ?? this.currentLevel,
      totalXp: totalXp ?? this.totalXp,
      coins: coins ?? this.coins,
      tickets: tickets ?? this.tickets,
      hints: hints ?? this.hints,
      lastTicketTime: lastTicketTime ?? this.lastTicketTime,
      lastDailyChallengeDate:
          lastDailyChallengeDate ?? this.lastDailyChallengeDate,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      completedQuoteIds: completedQuoteIds ?? this.completedQuoteIds,
      totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      totalMistakes: totalMistakes ?? this.totalMistakes,
    );
  }

  @override
  List<Object?> get props => [
    currentLevel,
    totalXp,
    coins,
    tickets,
    hints,
    lastTicketTime,
    lastDailyChallengeDate,
    dailyStreak,
    completedQuoteIds,
    totalHintsUsed,
    gamesPlayed,
    totalMistakes,
  ];
}
