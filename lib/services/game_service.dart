import 'package:flutter/material.dart';

import '../models/game_mode.dart';
import '../theme/app_theme.dart';
import 'word_repository.dart';

class GameService {
GameService._();

static final GameService instance = GameService._();

//==========================================================
// GAME STATE
//==========================================================

late String _targetWord;

late List<String> _letters;

late List<Color> _colors;

late List<int> _rowLengths;

late Map<String, Color> _keyboardColors;

late GameMode _mode;

int _currentRow = 0;

int _wordLength = 5;

bool _gameOver = false;

bool _isWin = false;

//==========================================================
// GETTERS
//==========================================================

String get targetWord => _targetWord;

int get wordLength => _wordLength;

int get currentRow => _currentRow;

int get maxAttempts => 7;

bool get gameOver => _gameOver;

bool get isWin => _isWin;

GameMode get mode => _mode;

Map<String, Color> get keyboardColors =>
Map.unmodifiable(_keyboardColors);

int get currentRowLength =>
_rowLengths[_currentRow];

bool get isCurrentRowFull =>
_rowLengths[_currentRow] ==
_wordLength;

bool get isCurrentRowEmpty =>
_rowLengths[_currentRow] == 0;

String get currentGuess {
final start =
_currentRow * _wordLength;

return _letters
.sublist(
start,
start + _wordLength,
)
.join();
}

List<String> get letters =>
List.unmodifiable(_letters);

List<Color> get colors =>
List.unmodifiable(_colors);

//==========================================================
// START NEW GAME
//==========================================================

void startNewGame(
int length,
GameMode mode,
) {
_mode = mode;

_wordLength = length;

_targetWord =
WordRepository.instance
.getRandomWord(length);

final totalCells =
maxAttempts * _wordLength;

_letters =
List.filled(totalCells, '');

_colors = List.filled(
totalCells,
AppTheme.tileBg,
);

_rowLengths = List.filled(
maxAttempts,
0,
);

_keyboardColors = {};

_currentRow = 0;

_gameOver = false;

_isWin = false;
}

//=========================
// PART 2 STARTS HERE
//=========================
//==========================================================
// LETTER INPUT
//==========================================================

bool addLetter(String letter) {
if (_gameOver) return false;

if (isCurrentRowFull) return false;

final index =
(_currentRow * _wordLength) +
_rowLengths[_currentRow];

_letters[index] = letter.toUpperCase();

_rowLengths[_currentRow]++;

return true;
}

bool deleteLetter() {
if (_gameOver) return false;

if (isCurrentRowEmpty) return false;

_rowLengths[_currentRow]--;

final index =
(_currentRow * _wordLength) +
_rowLengths[_currentRow];

_letters[index] = '';

return true;
}

//==========================================================
// SUBMIT GUESS
//==========================================================

SubmissionResult submitGuess() {
if (_gameOver) {
return SubmissionResult.gameOver;
}

if (!isCurrentRowFull) {
return SubmissionResult.incomplete;
}

//==============================
// PRACTICE MODE
//==============================

if (_mode == GameMode.practice) {
return SubmissionResult.valid;
}

//==============================
// CLASSIC MODE
//==============================

if (!WordRepository.instance.containsWord(
currentGuess,
)) {
return SubmissionResult.invalidWord;
}

return SubmissionResult.valid;
}

//==========================================================
// EVALUATE GUESS
//==========================================================

Future<void> evaluateGuess(
Function(
int index,
Color color,
) onTileReveal,
) async {

final startIndex =
_currentRow * _wordLength;

final guess = currentGuess;

final target = _targetWord;

final remaining = <String, int>{};

for (final letter in target.split('')) {
remaining[letter] =
(remaining[letter] ?? 0) + 1;
}

//==============================
// GREEN PASS
//==============================

for (int i = 0; i < _wordLength; i++) {

if (guess[i] == target[i]) {

_colors[startIndex + i] =
AppTheme.green;

_keyboardColors[guess[i]] =
AppTheme.green;

remaining[guess[i]] =
remaining[guess[i]]! - 1;

onTileReveal(
startIndex + i,
AppTheme.green,
);

await Future.delayed(
const Duration(
milliseconds: 120,
),
);
}
}

//==============================
// YELLOW / GREY PASS
//==============================

for (int i = 0; i < _wordLength; i++) {

if (_colors[startIndex + i] ==
AppTheme.green) {
continue;
}

final letter = guess[i];

if ((remaining[letter] ?? 0) > 0) {

_colors[startIndex + i] =
AppTheme.yellow;

if (_keyboardColors[letter] !=
AppTheme.green) {

_keyboardColors[letter] =
AppTheme.yellow;
}

remaining[letter] =
remaining[letter]! - 1;

onTileReveal(
startIndex + i,
AppTheme.yellow,
);
} else {

_colors[startIndex + i] =
AppTheme.grey;

_keyboardColors.putIfAbsent(
letter,
() => AppTheme.grey,
);

onTileReveal(
startIndex + i,
AppTheme.grey,
);
}

await Future.delayed(
const Duration(
milliseconds: 120,
),
);
}

if (guess == target) {
_isWin = true;
_gameOver = true;
return;
}

if (_currentRow >= maxAttempts - 1) {
_isWin = false;
_gameOver = true;
return;
}

_currentRow++;
}

//=========================
// PART 3 STARTS HERE
//=========================
  //==========================================================
  // TILE HELPERS
  //==========================================================

  String getLetterAt(
      int row,
      int col,
      ) {
    return _letters[
    (row * _wordLength) + col];
  }

  Color getColorAt(
      int row,
      int col,
      ) {
    return _colors[
    (row * _wordLength) + col];
  }

  //==========================================================
  // RESET GAME
  //==========================================================

  void reset() {
    startNewGame(
      _wordLength,
      _mode,
    );
  }
}

//==========================================================
// SUBMISSION RESULT
//==========================================================

enum SubmissionResult {
  valid,
  incomplete,
  invalidWord,
  gameOver,
}