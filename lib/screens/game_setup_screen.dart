import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/game_mode.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../theme/app_theme.dart';

import 'game_screen.dart';

class GameSetupScreen extends StatefulWidget {
  final GameMode mode;

  const GameSetupScreen({
    super.key,
    required this.mode,
  });

  @override
  State<GameSetupScreen> createState() =>
      _GameSetupScreenState();
}

class _GameSetupScreenState
    extends State<GameSetupScreen>
    with SingleTickerProviderStateMixin {

final AudioService audio = AudioService.instance;
final HapticService haptic = HapticService.instance;

int selectedLength = 5;

late AnimationController backgroundController;

@override
void initState() {
super.initState();

backgroundController = AnimationController(
vsync: this,
duration: const Duration(seconds: 10),
)..repeat();
}

@override
void dispose() {
backgroundController.dispose();
super.dispose();
}

bool get isPractice =>
widget.mode == GameMode.practice;

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: AppTheme.bgDark,

body: SafeArea(
child: Stack(
children: [

_buildAnimatedBackground(),

Center(
child: SingleChildScrollView(
padding: const EdgeInsets.all(24),

child: Container(
width: 430,

padding: const EdgeInsets.all(26),

decoration:
AppTheme.glassDecoration,

child: Column(
mainAxisSize:
MainAxisSize.min,

children: [

_buildTopBar(),

const SizedBox(height: 18),

Text(
isPractice
? "PRACTICE MODE"
: "CLASSIC MODE",

style:
AppTheme.titleLarge,
),

const SizedBox(height: 10),

Text(
isPractice
? "Play freely with any letter combinations."
: "Only valid dictionary words are accepted.",

textAlign:
TextAlign.center,

style:
AppTheme.bodyMedium
.copyWith(
color:
AppTheme.textMuted,
),
),

const SizedBox(height: 36),

Text(
"Choose Word Length",

style:
GoogleFonts.inter(
fontSize: 16,
fontWeight:
FontWeight.w700,
color: Colors.white,
),
),

const SizedBox(height: 24),

// Part 2 starts here...
Wrap(
spacing: 16,
runSpacing: 16,
alignment: WrapAlignment.center,

children: [

_buildLengthCard(5),

_buildLengthCard(6),

_buildLengthCard(7),
],
),

const SizedBox(height: 38),

SizedBox(
width: double.infinity,

child: FilledButton(
onPressed: () async {

await audio.tap();
await haptic.medium();

if (!mounted) return;

Navigator.push(
context,
MaterialPageRoute(
builder: (_) => GameScreen(
  mode: widget.mode,
wordLength: selectedLength,
),
),
);
},

style: FilledButton.styleFrom(
backgroundColor:
AppTheme.green,

foregroundColor:
Colors.white,

padding:
const EdgeInsets.symmetric(
vertical: 18,
),

shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(18),
),
),

child: Text(
isPractice
? "START PRACTICE"
: "START CLASSIC",

style:
GoogleFonts.inter(
fontWeight:
FontWeight.w800,
letterSpacing: 1,
fontSize: 16,
),
),
),
),
],
),
),
),
),
],
),
),
);
}

//==================================================
// TOP BAR
//==================================================

Widget _buildTopBar() {
return Row(
children: [

IconButton(
onPressed: () async {

await audio.tap();
await haptic.light();

if (!mounted) return;

Navigator.pop(context);
},

icon: const Icon(
Icons.arrow_back_ios_new_rounded,
),
),

const Spacer(),

Text(
"GAME SETUP",
style: AppTheme.titleMedium,
),

const Spacer(),

const SizedBox(width: 48),
],
);
}

//==================================================
// WORD LENGTH CARD
//==================================================

Widget _buildLengthCard(int length) {

final selected =
selectedLength == length;

return InkWell(

borderRadius:
BorderRadius.circular(22),

onTap: () async {

await haptic.selection();

setState(() {
selectedLength = length;
});
},

child: AnimatedContainer(

duration:
const Duration(milliseconds: 250),

curve: Curves.easeOutCubic,

width: 110,
height: 130,

decoration: BoxDecoration(

color: selected
? AppTheme.green
: AppTheme.surface,

borderRadius:
BorderRadius.circular(22),

border: Border.all(
color: selected
? AppTheme.green
: AppTheme.border,
width: 2,
),

boxShadow: selected
? [
AppTheme.glowShadow(
AppTheme.green,
blur: 20,
),
]
: [],
),

child: Column(
mainAxisAlignment:
MainAxisAlignment.center,

children: [

Text(
"$length",

style:
GoogleFonts.inter(
fontSize: 42,
fontWeight:
FontWeight.w900,

color: selected
? Colors.black
: Colors.white,
),
),

const SizedBox(height: 8),

Text(
"LETTERS",

style:
GoogleFonts.inter(
fontWeight:
FontWeight.w700,

letterSpacing: 1.5,

color: selected
? Colors.black87
: AppTheme.textMuted,
),
),
],
),
),
);
}

//==========================
// PART 3 CONTINUES BELOW...
  //==================================================
  // ANIMATED BACKGROUND
  //==================================================

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: backgroundController,
      builder: (_, __) {
        final t = backgroundController.value;

        return Stack(
          children: [

            Positioned(
              left: -120 + (sin(t * pi * 2) * 50),
              top: 70,
              child: _glow(
                color: AppTheme.green,
                size: 260,
              ),
            ),

            Positioned(
              right: -120 + (cos(t * pi * 2) * 40),
              top: 160,
              child: _glow(
                color: const Color(0xff9C27B0),
                size: 320,
              ),
            ),

            Positioned(
              bottom: -110,
              left: 50 + (sin(t * pi) * 35),
              child: _glow(
                color: Colors.blueAccent,
                size: 240,
              ),
            ),
          ],
        );
      },
    );
  }

  //==================================================
  // GLOW
  //==================================================

  Widget _glow({
    required Color color,
    required double size,
  }) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,

        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            radius: .95,
            colors: [
              color.withValues(alpha: .18),
              color.withValues(alpha: .08),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}