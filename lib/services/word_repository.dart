import 'dart:math';

import 'package:flutter/services.dart';

class WordRepository {
WordRepository._();

static final WordRepository instance = WordRepository._();

final Random _random = Random();

final Map<int, List<String>> _words = {
5: [],
6: [],
7: [],
};

bool _initialized = false;

bool get initialized => _initialized;
// ==========================================================
// INITIALIZE
// ==========================================================

Future<void> initialize() async {
if (_initialized) return;

final raw = await rootBundle.loadString(
'assets/words/words_alpha.txt',
);

final lines = raw.split('\n');

final five = <String>{};
final six = <String>{};
final seven = <String>{};

for (String word in lines) {
word = word.trim().toUpperCase();

// Keep only A-Z letters
if (!RegExp(r'^[A-Z]+$').hasMatch(word)) {
continue;
}

switch (word.length) {
case 5:
five.add(word);
break;

case 6:
six.add(word);
break;

case 7:
seven.add(word);
break;
}
}

_words[5] = five.toList()..shuffle();
_words[6] = six.toList()..shuffle();
_words[7] = seven.toList()..shuffle();

_initialized = true;
}
  // ==========================================================
  // RANDOM WORD
  // ==========================================================

  String getRandomWord(int length) {
    if (!_initialized) {
      throw Exception(
        'WordRepository is not initialized. Call initialize() first.',
      );
    }

    final list = _words[length];

    if (list == null || list.isEmpty) {
      throw Exception('No words available for length $length');
    }

    return list[_random.nextInt(list.length)];
  }

  // ==========================================================
  // VALIDATION
  // ==========================================================

  bool containsWord(String word) {
    if (!_initialized) return false;

    word = word.toUpperCase();

    final list = _words[word.length];

    if (list == null) return false;

    return list.contains(word);
  }

  // ==========================================================
  // HELPERS
  // ==========================================================

  int wordCount(int length) {
    return _words[length]?.length ?? 0;
  }

  List<String> getWords(int length) {
    return List.unmodifiable(_words[length] ?? []);
  }

  void clear() {
    _words[5]?.clear();
    _words[6]?.clear();
    _words[7]?.clear();
    _initialized = false;
  }
}