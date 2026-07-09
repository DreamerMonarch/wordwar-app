import 'package:shared_preferences/shared_preferences.dart';

/// =======================================================
/// WORDWAR STATS SERVICE
/// Stores and manages all player statistics.
/// =======================================================

class StatsService {
  StatsService._();

  static final StatsService instance = StatsService._();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _storage async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // =====================================================
  // KEYS
  // =====================================================

  static const String _gamesPlayed = 'games_played';
  static const String _gamesWon = 'games_won';
  static const String _gamesLost = 'games_lost';

  static const String _currentStreak = 'current_streak';
  static const String _bestStreak = 'best_streak';

  static const String _totalGuesses = 'total_guesses';
  static const String _fastestWin = 'fastest_win';

  static const String _guessDistribution = 'guess_distribution';

  // =====================================================
  // RECORD WIN
  // =====================================================

  Future<void> recordWin(int attempts) async {
    final prefs = await _storage;

    final played = (prefs.getInt(_gamesPlayed) ?? 0) + 1;
    final won = (prefs.getInt(_gamesWon) ?? 0) + 1;

    final streak = (prefs.getInt(_currentStreak) ?? 0) + 1;
    final best = prefs.getInt(_bestStreak) ?? 0;

    final guesses =
        (prefs.getInt(_totalGuesses) ?? 0) + attempts;

    final fastest = prefs.getInt(_fastestWin);

    await prefs.setInt(_gamesPlayed, played);
    await prefs.setInt(_gamesWon, won);
    await prefs.setInt(_currentStreak, streak);
    await prefs.setInt(_totalGuesses, guesses);

    if (streak > best) {
      await prefs.setInt(_bestStreak, streak);
    }

    if (fastest == null || attempts < fastest) {
      await prefs.setInt(_fastestWin, attempts);
    }

    await _updateDistribution(attempts);
  }

  // =====================================================
  // RECORD LOSS
  // =====================================================

  Future<void> recordLoss() async {
    final prefs = await _storage;

    await prefs.setInt(
      _gamesPlayed,
      (prefs.getInt(_gamesPlayed) ?? 0) + 1,
    );

    await prefs.setInt(
      _gamesLost,
      (prefs.getInt(_gamesLost) ?? 0) + 1,
    );

    await prefs.setInt(_currentStreak, 0);
  }

  // =====================================================
  // DISTRIBUTION
  // =====================================================

  Future<void> _updateDistribution(int attempts) async {
    final prefs = await _storage;

    final distribution =
        prefs.getStringList(_guessDistribution)
            ?.map(int.parse)
            .toList() ??
            List.filled(7, 0);

    if (attempts >= 1 && attempts <= 7) {
      distribution[attempts - 1]++;
    }

    await prefs.setStringList(
      _guessDistribution,
      distribution.map((e) => e.toString()).toList(),
    );
  }

  // =====================================================
  // READ
  // =====================================================

  Future<Map<String, dynamic>> getStats() async {
    final prefs = await _storage;

    final played = prefs.getInt(_gamesPlayed) ?? 0;
    final won = prefs.getInt(_gamesWon) ?? 0;
    final lost = prefs.getInt(_gamesLost) ?? 0;
    final totalGuesses =
        prefs.getInt(_totalGuesses) ?? 0;

    final distribution =
        prefs.getStringList(_guessDistribution)
            ?.map(int.parse)
            .toList() ??
            List.filled(7, 0);

    return {
      "played": played,
      "won": won,
      "lost": lost,

      "winRate":
      played == 0 ? 0 : ((won / played) * 100).round(),

      "currentStreak":
      prefs.getInt(_currentStreak) ?? 0,

      "bestStreak":
      prefs.getInt(_bestStreak) ?? 0,

      "averageGuesses":
      won == 0
          ? "0.0"
          : (totalGuesses / won).toStringAsFixed(1),

      "fastestWin":
      prefs.getInt(_fastestWin) ?? 0,

      "distribution": distribution,
    };
  }

  // =====================================================
  // HELPERS
  // =====================================================

  Future<int> gamesPlayed() async =>
      (await getStats())["played"];

  Future<int> gamesWon() async =>
      (await getStats())["won"];

  Future<int> currentStreak() async =>
      (await getStats())["currentStreak"];

  Future<int> bestStreak() async =>
      (await getStats())["bestStreak"];

  // =====================================================
  // RESET
  // =====================================================

  Future<void> reset() async {
    final prefs = await _storage;

    await prefs.remove(_gamesPlayed);
    await prefs.remove(_gamesWon);
    await prefs.remove(_gamesLost);

    await prefs.remove(_currentStreak);
    await prefs.remove(_bestStreak);

    await prefs.remove(_totalGuesses);
    await prefs.remove(_fastestWin);

    await prefs.remove(_guessDistribution);
  }
}