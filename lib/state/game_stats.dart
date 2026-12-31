import 'package:flutter/foundation.dart';
import '../models/quiz_models.dart';

/// Holds player progress for the active session.
/// Notifies listeners so Home Screen stays automatically updated.
class GameStats extends ChangeNotifier {
  int _highScore = 0;
  int _totalCoins = 0;
  int _bestStreak = 0;
  int _gamesPlayed = 0;
  bool _soundEnabled = true;
  bool _onlineMode = false;
  QuizLanguage _targetLanguage = QuizLanguage.defaultGujarati;
  final Map<String, int> _categoryBestScores = {};
  final Set<String> _seenQuestionIds = {};

  int get highScore => _highScore;
  int get totalCoins => _totalCoins;
  int get bestStreak => _bestStreak;
  int get gamesPlayed => _gamesPlayed;
  bool get soundEnabled => _soundEnabled;
  bool get onlineMode => _onlineMode;
  QuizLanguage get targetLanguage => _targetLanguage;
  bool get translateOnlineToGujarati => _targetLanguage.code != 'en';
  Set<String> get seenQuestionIds => Set.unmodifiable(_seenQuestionIds);

  void setOnlineMode(bool enabled) {
    if (_onlineMode == enabled) return;
    _onlineMode = enabled;
    notifyListeners();
  }

  void setTargetLanguage(QuizLanguage language) {
    if (_targetLanguage.code == language.code) return;
    _targetLanguage = language;
    notifyListeners();
  }

  int bestScoreForCategory(String categoryId) =>
      _categoryBestScores[categoryId] ?? 0;

  void markQuestionsSeen({
    required Iterable<String> playedIds,
    required Iterable<String> allCategoryQuestionIds,
  }) {
    _seenQuestionIds.addAll(playedIds);
    final allInCat = allCategoryQuestionIds.toSet();
    // If every question in this pool has been played, reset this pool's seen list
    // so the next cycle starts completely fresh.
    if (allInCat.isNotEmpty && allInCat.every(_seenQuestionIds.contains)) {
      _seenQuestionIds.removeAll(allInCat);
    }
    notifyListeners();
  }

  int unseenCount(Iterable<String> poolIds) =>
      poolIds.where((id) => !_seenQuestionIds.contains(id)).length;

  void resetSeenQuestions() {
    _seenQuestionIds.clear();
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }

  /// Records a completed round and returns true if a new overall high score was set.
  bool recordGame({
    required String categoryId,
    required int score,
    required int coinsEarned,
    required int maxStreak,
  }) {
    final bool isNewOverallHigh = score > _highScore;
    if (isNewOverallHigh) {
      _highScore = score;
    }

    final int prevCategoryBest = _categoryBestScores[categoryId] ?? 0;
    if (score > prevCategoryBest) {
      _categoryBestScores[categoryId] = score;
    }

    if (maxStreak > _bestStreak) {
      _bestStreak = maxStreak;
    }

    _totalCoins += coinsEarned;
    _gamesPlayed += 1;
    notifyListeners();
    return isNewOverallHigh;
  }
}
