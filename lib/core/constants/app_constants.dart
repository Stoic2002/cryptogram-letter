/// App-wide constants for the Cryptogram Letter game
library;

/// Game configuration constants
class GameConfig {
  GameConfig._();

  /// Maximum mistakes allowed before game over
  static const int maxMistakes = 3;

  /// Maximum tickets player can have
  static const int maxTickets = 5;

  /// Time in minutes for 1 ticket to regenerate
  static const int ticketRegenMinutes = 30;

  /// Initial coins for new players
  static const int initialCoins = 100;

  /// Initial tickets for new players
  static const int initialTickets = 5;
}

/// Reward configuration
class RewardConfig {
  RewardConfig._();

  /// Perfect completion (0 mistakes)
  static const int perfectXp = 100;
  static const int perfectCoins = 30;

  /// Good completion (1-2 mistakes)
  static const int goodXp = 75;
  static const int goodCoins = 20;

  /// Completed (3 mistakes)
  static const int completedXp = 50;
  static const int completedCoins = 10;
}

/// Hint cost configuration
class HintConfig {
  HintConfig._();

  /// Cost to reveal one letter
  static const int revealLetterCost = 50;

  /// Cost to reveal a random word
  static const int revealWordCost = 100;

  /// Max hints per level
  static const int maxHintsPerLevel = 3;
}

/// Asset paths
class AssetPaths {
  AssetPaths._();

  static const String quotesJson = 'assets/data/quotes.json';
}

/// Hive box names
class HiveBoxes {
  HiveBoxes._();

  static const String userProgress = 'user_progress';
  static const String settings = 'settings';
}
