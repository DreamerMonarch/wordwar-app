import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

class ResultSheet extends StatefulWidget {
  final bool won;
  final String word;
  final int attempts;
  final Map<String, dynamic> stats;
  final VoidCallback onContinue;
  final VoidCallback onMenu;

  const ResultSheet({
    super.key,
    required this.won,
    required this.word,
    required this.attempts,
    required this.stats,
    required this.onContinue,
    required this.onMenu,
  });

  static Future<void> show(
      BuildContext context, {
        required bool won,
        required String word,
        required int attempts,
        required Map<String, dynamic> stats,
        required VoidCallback onContinue,
        required VoidCallback onMenu,
      }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder: (_) => ResultSheet(
        won: won,
        word: word,
        attempts: attempts,
        stats: stats,
        onContinue: onContinue,
        onMenu: onMenu,
      ),
    );
  }

  @override
  State<ResultSheet> createState() => _ResultSheetState();
}

class _ResultSheetState extends State<ResultSheet>
    with SingleTickerProviderStateMixin {

late final AnimationController _controller;

late final Animation<double> _fade;

late final Animation<Offset> _slide;

late final ConfettiController _confetti;

@override
void initState() {
super.initState();

_controller = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 450),
);

_fade = CurvedAnimation(
parent: _controller,
curve: Curves.easeOut,
);

_slide = Tween<Offset>(
begin: const Offset(0, .30),
end: Offset.zero,
).animate(
CurvedAnimation(
parent: _controller,
curve: Curves.easeOutBack,
),
);

_confetti = ConfettiController(
duration: const Duration(seconds: 2),
);

_controller.forward();

if (widget.won) {
_confetti.play();
}
}

@override
void dispose() {
_controller.dispose();
_confetti.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
final bottom = MediaQuery.of(context).padding.bottom;

return FadeTransition(
opacity: _fade,
child: SlideTransition(
position: _slide,
child: Stack(
alignment: Alignment.topCenter,
children: [

if (widget.won)
ConfettiWidget(
confettiController: _confetti,
blastDirectionality:
BlastDirectionality.explosive,
emissionFrequency: .05,
numberOfParticles: 20,
gravity: .28,
shouldLoop: false,
),

ClipRRect(
borderRadius: const BorderRadius.vertical(
top: Radius.circular(34),
),

child: BackdropFilter(
filter: ImageFilter.blur(
sigmaX: 16,
sigmaY: 16,
),

child: Container(
padding: EdgeInsets.fromLTRB(
26,
34,
26,
bottom + 26,
),

decoration: BoxDecoration(
borderRadius:
const BorderRadius.vertical(
top: Radius.circular(34),
),

gradient: LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [

Colors.white.withValues(
alpha: .05,
),

AppTheme.surface.withValues(
alpha: .97,
),

AppTheme.surfaceLight.withValues(
alpha: .98,
),
],
),

border: Border.all(
color: Colors.white.withValues(
alpha: .08,
),
),

boxShadow: [
BoxShadow(
color: Colors.black.withValues(
alpha: .45,
),
blurRadius: 40,
offset: const Offset(0, -12),
),
],
),

child: Column(
mainAxisSize: MainAxisSize.min,
children: [

Container(
width: 52,
height: 5,
decoration: BoxDecoration(
color: AppTheme.border,
borderRadius:
BorderRadius.circular(50),
),
),

const SizedBox(height: 28),

_buildHeader(),

const SizedBox(height: 28),

_buildWord(),

const SizedBox(height: 28),
_buildStats(),

const SizedBox(height: 32),

_buildButtons(),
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

// ==========================================================
// HEADER
// ==========================================================

Widget _buildHeader() {
final color =
widget.won ? AppTheme.green : AppTheme.grey;

final icon = widget.won
? Icons.emoji_events_rounded
: Icons.sentiment_dissatisfied_rounded;

return Column(
children: [

AnimatedContainer(
duration: const Duration(milliseconds: 450),
width: 92,
height: 92,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
colors: [
color.withValues(alpha: .30),
color.withValues(alpha: .10),
Colors.transparent,
],
),
boxShadow: [
AppTheme.glowShadow(
color,
blur: 34,
),
],
),
child: Icon(
icon,
color: color,
size: 52,
),
),

const SizedBox(height: 22),

Text(
widget.won
? "CONGRATULATIONS!"
: "GAME OVER",
style: GoogleFonts.inter(
fontSize: 26,
fontWeight: FontWeight.w900,
color: Colors.white,
letterSpacing: 1.2,
),
textAlign: TextAlign.center,
),

const SizedBox(height: 8),

Text(
widget.won
? "Solved in ${widget.attempts} attempts"
: "Better luck next time",
style: GoogleFonts.inter(
fontSize: 15,
fontWeight: FontWeight.w600,
color: AppTheme.textMuted,
),
),
],
);
}

// ==========================================================
// WORD
// ==========================================================

Widget _buildWord() {
return Container(
padding: const EdgeInsets.symmetric(
horizontal: 26,
vertical: 14,
),
decoration: BoxDecoration(
color: AppTheme.surfaceLight,
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: widget.won
? AppTheme.green
: AppTheme.border,
),
),
child: Text(
widget.word,
style: GoogleFonts.inter(
fontSize: 30,
fontWeight: FontWeight.w900,
letterSpacing: 5,
color: widget.won
? AppTheme.green
: Colors.white,
),
),
);
}

// ==========================================================
// STATS
// ==========================================================

Widget _buildStats() {
return Row(
children: [

Expanded(
child: _statCard(
Icons.flag_rounded,
"${widget.attempts}",
"Attempts",
),
),

const SizedBox(width: 10),

Expanded(
child: _statCard(
Icons.local_fire_department_rounded,
"${widget.stats["currentStreak"]}",
"Streak",
),
),

const SizedBox(width: 10),

Expanded(
child: _statCard(
Icons.bar_chart_rounded,
"${widget.stats["winRate"]}%",
"Win Rate",
),
),
],
);
}

Widget _statCard(
IconData icon,
String value,
String label,
) {
return Container(
padding: const EdgeInsets.symmetric(
vertical: 18,
),
decoration: BoxDecoration(
color: AppTheme.surfaceLight,
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: AppTheme.border,
),
),
child: Column(
children: [

Icon(
icon,
color: AppTheme.green,
size: 20,
),

const SizedBox(height: 10),

Text(
value,
style: GoogleFonts.inter(
fontSize: 22,
fontWeight: FontWeight.w900,
color: Colors.white,
),
),

const SizedBox(height: 4),

Text(
label,
style: GoogleFonts.inter(
fontSize: 11,
fontWeight: FontWeight.w700,
color: AppTheme.textMuted,
),
),
],
),
);
}
  // ==========================================================
  // BUTTONS
  // ==========================================================

  Widget _buildButtons() {
    return Column(
      children: [

        SizedBox(
          width: double.infinity,
          height: 58,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppTheme.buttonGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                AppTheme.glowShadow(
                  AppTheme.green,
                  blur: 20,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: widget.onContinue,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                shadowColor: Colors.transparent,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [

                  Icon(
                    Icons.refresh_rounded,
                  ),

                  SizedBox(width: 10),

                  Text(
                    "PLAY AGAIN",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: widget.onMenu,
            icon: const Icon(
              Icons.home_rounded,
            ),
            label: const Text(
              "MAIN MENU",
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: BorderSide(
                color: AppTheme.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}