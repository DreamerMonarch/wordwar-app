import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import '../services/audio_service.dart';
import '../services/game_service.dart';
import '../services/haptic_service.dart';
import '../services/stats_service.dart';
import '../services/achievement_service.dart';

import '../theme/app_theme.dart';

import '../widgets/game/keyboard_widget.dart';
import '../widgets/game/tile_grid_widget.dart';

import '../widgets/overlays/result_sheet.dart';

import '../models/game_mode.dart';

class GameScreen extends StatefulWidget {

  final GameMode mode;
  final int wordLength;

  const GameScreen({
    super.key,
    required this.mode,
    required this.wordLength,
  });

  @override
  State<GameScreen> createState() =>
      _GameScreenState();
}



class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
final GameService game = GameService.instance;
final AudioService audio = AudioService.instance;
final HapticService haptic = HapticService.instance;
final StatsService stats = StatsService.instance;
final AchievementService achievements =
AchievementService.instance;

late final ConfettiController confetti;

late final AnimationController boardController;
late final AnimationController keyboardController;

late final Animation<double> boardFade;
late final Animation<double> keyboardFade;
late final Animation<Offset> keyboardSlide;

bool busy = false;
bool keyboardVisible = true;

@override
void initState() {
super.initState();

game.startNewGame( widget.wordLength, widget.mode,);

confetti = ConfettiController(
duration: const Duration(seconds: 2),
);

boardController = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 500),
);

keyboardController = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 350),
);

boardFade = CurvedAnimation(
parent: boardController,
curve: Curves.easeOutCubic,
);

keyboardFade = CurvedAnimation(
parent: keyboardController,
curve: Curves.easeOut,
);

keyboardSlide = Tween<Offset>(
begin: const Offset(0, 1),
end: Offset.zero,
).animate(
CurvedAnimation(
parent: keyboardController,
curve: Curves.easeOutBack,
),
);

boardController.forward();
keyboardController.forward();
}

@override
void dispose() {
confetti.dispose();
boardController.dispose();
keyboardController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return PopScope(
canPop: !keyboardVisible,
onPopInvokedWithResult: (didPop, result) {
if (didPop) return;

if (keyboardVisible) {
_hideKeyboard();
}
},
child: Scaffold(
backgroundColor: AppTheme.bgDark,
body: SafeArea(
child: Stack(
children: [

_backgroundGlow(
alignment: Alignment.topRight,
color: const Color(0xff9C27B0),
size: 320,
),

_backgroundGlow(
alignment: Alignment.bottomLeft,
color: AppTheme.green,
size: 280,
),

Align(
alignment: Alignment.topCenter,
child: ConfettiWidget(
confettiController: confetti,
blastDirectionality:
BlastDirectionality.explosive,
emissionFrequency: .04,
gravity: .28,
numberOfParticles: 22,
),
),

AnimatedPadding(
duration: const Duration(milliseconds: 250),
curve: Curves.easeOutCubic,
padding: EdgeInsets.only(
bottom: keyboardVisible ? 260 : 0,
),
child: Column(
children: [

_buildTopBar(),

const SizedBox(height: 14),

_buildProgress(),

const SizedBox(height: 20),

Expanded(
child: FadeTransition(
opacity: boardFade,
child: ScaleTransition(
scale: Tween<double>(
begin: .95,
end: 1,
).animate(
CurvedAnimation(
parent: boardController,
curve: Curves.easeOutBack,
),
),
child: TileGridWidget(
game: game,
onTileTap: _showKeyboard,
),
),
),
),

const SizedBox(height: 16),

if (!keyboardVisible)
Padding(
padding:
const EdgeInsets.only(bottom: 18),
child: FilledButton.icon(
onPressed: _showKeyboard,
icon:
const Icon(Icons.keyboard_alt),
label:
const Text("Open Keyboard"),
),
),
],
),
),

if (keyboardVisible)
Align(
alignment: Alignment.bottomCenter,
child: SlideTransition(
position: keyboardSlide,
child: FadeTransition(
opacity: keyboardFade,
child: KeyboardWidget(
  keyColors: game.keyboardColors,
  onKeyTap: _onKeyPressed,
),
),
),
),
  _loadingOverlay(),
],
),
),
),
);
}

//==========================================================
// TOP BAR
//==========================================================

Widget _buildTopBar() {
return Padding(
padding: const EdgeInsets.fromLTRB(
18,
14,
18,
0,
),
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 10,
vertical: 8,
),
decoration: AppTheme.glassDecoration,
child: Row(
children: [

IconButton(
onPressed: () async {
await audio.tap();
await haptic.light();

if (!mounted) return;

Navigator.pop(context);
},
icon: const Icon(
Icons.arrow_back_ios_new,
),
),

Expanded(
child: Column(
children: [

Text(
"WORDWAR",
style: AppTheme.titleMedium,
),

const SizedBox(height: 4),

Text(
  "${widget.wordLength}-LETTER • "
      "${widget.mode == GameMode.practice ? "Practice" : "Classic"}",
style: AppTheme.labelSmall.copyWith(
color: AppTheme.textMuted,
),
),
],
),
),

IconButton(
onPressed: () async {

final s = await stats.getStats();

if (!mounted) return;

ResultSheet.show(
context,
won: false,
word: game.targetWord,
attempts: game.currentRow + 1,
stats: s,
onContinue: () {
Navigator.pop(context);
},
onMenu: () {
Navigator.pop(context);
},
);
},
icon: const Icon(
Icons.bar_chart_rounded,
),
),
],
),
),
);
}

//==========================================================
// PROGRESS
//==========================================================

Widget _buildProgress() {
return Padding(
padding: const EdgeInsets.symmetric(
horizontal: 24,
),
child: Column(
children: [

Row(
mainAxisAlignment:
MainAxisAlignment.spaceBetween,
children: [

Text(
"Attempt ${game.currentRow + 1}",
style: AppTheme.bodyMedium,
),

Text(
"${game.maxAttempts}",
style: AppTheme.bodyMedium.copyWith(
color: AppTheme.textMuted,
),
),
],
),

const SizedBox(height: 10),

ClipRRect(
borderRadius:
BorderRadius.circular(100),
child: LinearProgressIndicator(
value:
(game.currentRow + 1) /
game.maxAttempts,
minHeight: 9,
backgroundColor:
AppTheme.surfaceLight,
valueColor:
const AlwaysStoppedAnimation(
AppTheme.green,
),
),
),
],
),
);
}

// ---------- Part 2 starts below ----------
//==========================================================
// KEYBOARD INPUT
//==========================================================

Future<void> _onKeyPressed(String key) async {
if (busy || game.gameOver) return;

switch (key) {
case "ENTER":
await _submitGuess();
return;

case "←":
if (game.deleteLetter()) {
await audio.delete();
await haptic.light();

if (mounted) {
setState(() {});
}
}
return;

default:
if (game.addLetter(key)) {
await audio.tap();
await haptic.selection();

if (mounted) {
setState(() {});
}
}
}
}

//==========================================================
// SUBMIT GUESS
//==========================================================

Future<void> _submitGuess() async {
if (busy) return;

final result = game.submitGuess();

switch (result) {
case SubmissionResult.incomplete:
await audio.invalid();
await haptic.heavy();

_showSnackBar(
"Not enough letters",
);
return;

case SubmissionResult.invalidWord:
await audio.invalid();
await haptic.heavy();

_showSnackBar(
"Word not in dictionary",
);
return;

case SubmissionResult.gameOver:
return;

case SubmissionResult.valid:
break;
}

busy = true;

await game.evaluateGuess(
(index, color) async {
await audio.reveal();

if (mounted) {
setState(() {});
}

await Future.delayed(
const Duration(milliseconds: 120),
);
},
);

busy = false;

if (!mounted) return;

setState(() {});

if (game.gameOver) {
await _finishGame();
}
}

//==========================================================
// SNACKBAR
//==========================================================

void _showSnackBar(String message) {
ScaffoldMessenger.of(context)
.hideCurrentSnackBar();

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
behavior: SnackBarBehavior.floating,
elevation: 10,
backgroundColor: AppTheme.surfaceLight,
duration: const Duration(milliseconds: 1100),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(16),
),
content: Center(
child: Text(
message,
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
),
),
);
}

//==========================================================
// GAME FINISH
//==========================================================

Future<void> _finishGame() async {
if (game.isWin) {
confetti.play();

await audio.win();
await haptic.heavy();

await stats.recordWin(
game.currentRow + 1,
);
} else {
await audio.lose();
await haptic.vibrate();

await stats.recordLoss();
}

final currentStats =
await stats.getStats();

String? unlockedAchievement;

if (game.isWin) {
unlockedAchievement =
await achievements.checkAchievements(
totalWins:
currentStats["won"] ?? 0,
streak:
currentStats["currentStreak"] ?? 0,
attempts:
game.currentRow + 1,
);
}

if (!mounted) return;

await ResultSheet.show(
context,
won: game.isWin,
word: game.targetWord,
attempts: game.currentRow + 1,
stats: currentStats,

onContinue: () {
Navigator.pop(context);
_newGame();
},

onMenu: () {
Navigator.pop(context);
Navigator.pop(context);
},
);

if (!mounted) return;

if (unlockedAchievement != null) {
ScaffoldMessenger.of(context)
.showSnackBar(
SnackBar(
behavior:
SnackBarBehavior.floating,
duration:
const Duration(seconds: 3),
backgroundColor:
AppTheme.green,

shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(18),
),

content: Row(
children: [

const Text(
"🏆",
style: TextStyle(
fontSize: 26,
),
),

const SizedBox(width: 14),

Expanded(
child: Column(
mainAxisSize:
MainAxisSize.min,
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

const Text(
"Achievement Unlocked!",
style: TextStyle(
color: Colors.white,
fontWeight:
FontWeight.bold,
),
),

Text(
unlockedAchievement,
style:
const TextStyle(
color: Colors.white,
),
),
],
),
),
],
),
),
);
}
}

//==========================================================
// NEW GAME
//==========================================================

void _newGame() {
game.startNewGame(
widget.wordLength, widget.mode,
);

setState(() {
busy = false;
keyboardVisible = true;
});

boardController.forward(
from: 0,
);

keyboardController.forward(
from: 0,
);
}

//------------- PART 3 STARTS BELOW -------------
//==========================================================
// SHOW KEYBOARD
//==========================================================

  void _showKeyboard() {
    if (keyboardVisible) return;

    setState(() {
      keyboardVisible = true;
    });

    keyboardController.forward();
  }

//==========================================================
// HIDE KEYBOARD
//==========================================================

  void _hideKeyboard() {
    if (!keyboardVisible) return;

    keyboardController.reverse().then((_) {
      if (!mounted) return;

      setState(() {
        keyboardVisible = false;
      });
    });
  }

//==========================================================
// BACKGROUND GLOW
//==========================================================

  Widget _backgroundGlow({
    required Alignment alignment,
    required Color color,
    required double size,
  }) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              radius: .9,
              colors: [
                color.withValues(alpha: .18),
                color.withValues(alpha: .10),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

//==========================================================
// OPTIONAL LOADING OVERLAY
//==========================================================

  Widget _loadingOverlay() {
    return IgnorePointer(
      ignoring: !busy,
      child: AnimatedOpacity(
        opacity: busy ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: Container(
          color: Colors.black.withValues(alpha: .15),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }

//==========================================================
// PREMIUM GLASS CARD
//==========================================================

  Widget glassCard({
    required Widget child,
    EdgeInsets padding =
    const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: AppTheme.glassDecoration,
      child: child,
    );
  }
}