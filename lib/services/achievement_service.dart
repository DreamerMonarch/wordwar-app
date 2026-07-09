import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AchievementService {
  AchievementService._();

  static final AchievementService instance = AchievementService._();

  static const String _key = "wordwar_achievements";

  final List<Map<String, dynamic>> _allAchievements = [
    {
      "id": "first_win",
      "title": "First Victory",
      "description": "Win your first game.",
      "icon": "🏆",
    },
    {
      "id": "ten_wins",
      "title": "Winner",
      "description": "Win 10 games.",
      "icon": "🥇",
    },
    {
      "id": "fifty_wins",
      "title": "Champion",
      "description": "Win 50 games.",
      "icon": "👑",
    },
    {
      "id": "hundred_wins",
      "title": "Word Master",
      "description": "Win 100 games.",
      "icon": "💎",
    },
    {
      "id": "streak_5",
      "title": "On Fire",
      "description": "Reach a 5 game streak.",
      "icon": "🔥",
    },
    {
      "id": "streak_10",
      "title": "Unstoppable",
      "description": "Reach a 10 game streak.",
      "icon": "⚡",
    },
    {
      "id": "perfect",
      "title": "Perfect Guess",
      "description": "Solve in one attempt.",
      "icon": "🎯",
    },
    {
      "id": "night_player",
      "title": "Night Owl",
      "description": "Play after 10 PM.",
      "icon": "🌙",
    },
  ];

  Future<List<String>> unlockedIds() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(_key) ?? [];
  }

  Future<bool> isUnlocked(String id) async {
    final list = await unlockedIds();

    return list.contains(id);
  }

  Future<void> unlock(String id) async {
    final prefs = await SharedPreferences.getInstance();

    final list = prefs.getStringList(_key) ?? [];

    if (!list.contains(id)) {
      list.add(id);
      await prefs.setStringList(_key, list);
    }
  }

  Future<List<Map<String, dynamic>>> unlockedAchievements() async {
    final ids = await unlockedIds();

    return _allAchievements
        .where((a) => ids.contains(a["id"]))
        .toList();
  }

  Future<List<Map<String, dynamic>>> lockedAchievements() async {
    final ids = await unlockedIds();

    return _allAchievements
        .where((a) => !ids.contains(a["id"]))
        .toList();
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }

  Future<String?> checkAchievements({
    required int totalWins,
    required int streak,
    required int attempts,
  }) async {
    if (totalWins >= 1 && !await isUnlocked("first_win")) {
      await unlock("first_win");
      return "First Victory";
    }

    if (totalWins >= 10 && !await isUnlocked("ten_wins")) {
      await unlock("ten_wins");
      return "Winner";
    }

    if (totalWins >= 50 && !await isUnlocked("fifty_wins")) {
      await unlock("fifty_wins");
      return "Champion";
    }

    if (totalWins >= 100 && !await isUnlocked("hundred_wins")) {
      await unlock("hundred_wins");
      return "Word Master";
    }

    if (streak >= 5 && !await isUnlocked("streak_5")) {
      await unlock("streak_5");
      return "On Fire";
    }

    if (streak >= 10 && !await isUnlocked("streak_10")) {
      await unlock("streak_10");
      return "Unstoppable";
    }

    if (attempts == 1 && !await isUnlocked("perfect")) {
      await unlock("perfect");
      return "Perfect Guess";
    }

    final hour = DateTime.now().hour;

    if (hour >= 22 && !await isUnlocked("night_player")) {
      await unlock("night_player");
      return "Night Owl";
    }

    return null;
  }

  String exportAchievements(List<Map<String, dynamic>> list) {
    return const JsonEncoder.withIndent("  ").convert(list);
  }

  List<Map<String, dynamic>> get allAchievements =>
      List.unmodifiable(_allAchievements);
}