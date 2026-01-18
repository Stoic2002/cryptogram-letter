import 'dart:async';
import '../../core/constants/app_constants.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/repositories/user_progress_repository.dart';

/// Use case for managing ticket system with time-based regeneration
class TicketManager {
  final UserProgressRepository _repository;
  Timer? _timer;
  void Function(UserProgress)? _onTicketUpdate;

  TicketManager(this._repository);

  /// Start listening for ticket regeneration
  void startListening(void Function(UserProgress) callback) {
    _onTicketUpdate = callback;
    _checkAndRegenerate();

    // Check every minute
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAndRegenerate();
    });
  }

  /// Stop listening
  void stopListening() {
    _timer?.cancel();
    _timer = null;
    _onTicketUpdate = null;
  }

  /// Check and regenerate tickets if needed
  Future<void> _checkAndRegenerate() async {
    final updated = await _repository.regenerateTickets();
    _onTicketUpdate?.call(updated);
  }

  /// Use a ticket for playing
  Future<bool> useTicket() async {
    final result = await _repository.useTicket();
    if (result != null) {
      _onTicketUpdate?.call(result);
      return true;
    }
    return false;
  }

  /// Check if player can play
  bool canPlay() {
    final progress = _repository.getProgress();
    return progress.tickets > 0;
  }

  /// Get current ticket count
  int getCurrentTickets() {
    return _repository.getProgress().tickets;
  }

  /// Get time until next ticket
  Duration getTimeUntilNextTicket() {
    return _repository.getTimeUntilNextTicket();
  }

  /// Format remaining time as string
  String formatTimeRemaining() {
    final duration = getTimeUntilNextTicket();
    final progress = _repository.getProgress();

    if (progress.tickets >= GameConfig.maxTickets) {
      return 'Penuh';
    }

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Dispose resources
  void dispose() {
    stopListening();
  }
}
