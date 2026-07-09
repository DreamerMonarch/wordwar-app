import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/game_mode.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';

import '../widgets/overlays/settings_sheet.dart';
import '../widgets/overlays/stats_sheet.dart';

import 'game_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

final AudioService audio = AudioService.instance;
final HapticService haptic = HapticService.instance;
final StatsService stats = StatsService.instance;

late AnimationController backgroundController;

@override
void initState() {
super.initState();

backgroundController = AnimationController(
vsync: this,
duration: const Duration(seconds: 12),
)..repeat();
}

@override
void dispose() {
backgroundController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {

return Scaffold(
backgroundColor: AppTheme.bgDark,

body: SafeArea(
child: Stack(
children: [

_buildAnimatedBackground(),

Padding(
padding: const EdgeInsets.symmetric(
horizontal: 22,
vertical: 18,
),

child: Column(
children: [

_buildTopBar(),

const Spacer(),

ShaderMask(
shaderCallback: (bounds) =>
AppTheme.logoGradient.createShader(bounds),

child: Text(
"WORDWAR",
style: AppTheme.displayLarge.copyWith(
color: Colors.white,
),
),
),

const SizedBox(height: 14),

Text(
"The Ultimate Word Battle",
style: GoogleFonts.inter(
color: AppTheme.textMuted,
fontSize: 16,
fontWeight: FontWeight.w600,
),
),

const SizedBox(height: 55),

_buildModeCard(
icon: "🟢",
title: "Practice",
subtitle:
"Play freely with any letter combination.",
mode: GameMode.practice,
),

const SizedBox(height: 18),

_buildModeCard(
icon: "🏆",
title: "Classic",
subtitle:
"Official dictionary challenge.",
mode: GameMode.classic,
),

const Spacer(),

Text(
"Version 1.0",
style: AppTheme.labelSmall.copyWith(
color: AppTheme.textMuted,
),
),

const SizedBox(height: 14),
],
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
mainAxisAlignment:
MainAxisAlignment.spaceBetween,

children: [

Container(
padding: const EdgeInsets.symmetric(
horizontal: 18,
vertical: 10,
),

decoration: AppTheme.glassDecoration,

child: Text(
"WORDWAR",
style: GoogleFonts.inter(
fontWeight: FontWeight.w800,
color: AppTheme.green,
letterSpacing: 2,
),
),
),

Row(
children: [

_iconButton(
Icons.bar_chart_rounded,
() async {

final s =
await stats.getStats();

if (!mounted) return;

StatsSheet.show(
context,
s,
);
},
),

const SizedBox(width: 10),

_iconButton(
Icons.settings_rounded,
() {

SettingsSheet.show(
context,
);
},
),
],
),
],
);
}

//==================================================
// MODE CARD
//==================================================

Widget _buildModeCard({

required String icon,
required String title,
required String subtitle,
required GameMode mode,

}) {

return InkWell(

borderRadius:
BorderRadius.circular(24),

onTap: () async {

await audio.tap();
await haptic.medium();

if (!mounted) return;

Navigator.push(

context,

MaterialPageRoute(

builder: (_) =>

GameSetupScreen(
mode: mode,
),

),

);
},

child: Container(

padding: const EdgeInsets.all(22),

decoration: AppTheme.glassDecoration,

child: Row(

children: [

Text(
icon,
style: const TextStyle(
fontSize: 34,
),
),

const SizedBox(width: 18),

Expanded(

child: Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children: [

Text(
title,
style:
AppTheme.titleMedium,
),

const SizedBox(height: 6),

Text(
subtitle,
style:
AppTheme.bodyMedium.copyWith(
color:
AppTheme.textMuted,
),
),
],
),
),

const Icon(
Icons.arrow_forward_ios_rounded,
color: Colors.white54,
),
],
),
),
);
}

//=====================
// PART 2 CONTINUES...
  //==================================================
  // ICON BUTTON
  //==================================================

  Widget _iconButton(
      IconData icon,
      VoidCallback onTap,
      ) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),

      onTap: () async {
        await audio.tap();
        await haptic.light();

        if (!mounted) return;

        onTap();
      },

      child: Container(
        width: 52,
        height: 52,

        decoration: AppTheme.glassDecoration,

        child: Icon(
          icon,
          color: Colors.white70,
          size: 24,
        ),
      ),
    );
  }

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
              left: -100 + (sin(t * pi * 2) * 40),
              top: 120,
              child: _glow(
                color: AppTheme.green,
                size: 260,
              ),
            ),

            Positioned(
              right: -90,
              top: 60 + (cos(t * pi * 2) * 35),
              child: _glow(
                color: const Color(0xff9C27B0),
                size: 320,
              ),
            ),

            Positioned(
              bottom: -120,
              left: 30,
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