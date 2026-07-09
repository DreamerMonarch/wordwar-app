import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import '../../services/settings_service.dart';
import '../../services/audio_service.dart';
import '../../services/haptic_service.dart';

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SettingsSheet(),
    );
  }
}

class _SettingsSheetState extends State<SettingsSheet>
    with SingleTickerProviderStateMixin {

final SettingsService settings = SettingsService.instance;

bool sound = true;
bool haptic = true;

bool loading = true;

late final AnimationController controller;
late final Animation<double> fade;
late final Animation<Offset> slide;

@override
void initState() {
super.initState();

controller = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 450),
);

fade = CurvedAnimation(
parent: controller,
curve: Curves.easeOut,
);

slide = Tween(
begin: const Offset(0, .25),
end: Offset.zero,
).animate(
CurvedAnimation(
parent: controller,
curve: Curves.easeOutBack,
),
);

controller.forward();

_load();
}

Future<void> _load() async {

sound = await settings.isSoundEnabled();
haptic = await settings.isHapticEnabled();

if (!mounted) return;

setState(() {
loading = false;
});
}

@override
void dispose() {
controller.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {

if (loading) {
return const Center(
child: CircularProgressIndicator(),
);
}

final bottom =
MediaQuery.of(context).padding.bottom;

return FadeTransition(
opacity: fade,
child: SlideTransition(
position: slide,
child: ClipRRect(
borderRadius: const BorderRadius.vertical(
top: Radius.circular(34),
),
child: BackdropFilter(
filter: ImageFilter.blur(
sigmaX: 18,
sigmaY: 18,
),
child: Container(
padding: EdgeInsets.fromLTRB(
24,
26,
24,
bottom + 24,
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

Colors.white.withValues(alpha: .05),

AppTheme.surface.withValues(alpha: .96),

AppTheme.surfaceLight.withValues(alpha: .98),

],
),
border: Border.all(
color: Colors.white.withValues(
alpha: .08,
),
),
),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [

Container(
width: 50,
height: 5,
decoration: BoxDecoration(
color: AppTheme.border,
borderRadius:
BorderRadius.circular(100),
),
),

const SizedBox(height: 24),

_buildHeader(),

const SizedBox(height: 30),

_buildSwitchTile(
icon: Icons.volume_up_rounded,
title: "Sound Effects",
subtitle:
"Keyboard, win and reveal sounds",
value: sound,
onChanged: (v) async {

await settings.setSoundEnabled(v);

setState(() {
sound = v;
});

if (v) {
await AudioService.instance.tap();
}
},
),

const SizedBox(height: 14),

_buildSwitchTile(
icon: Icons.vibration,
title: "Haptic Feedback",
subtitle:
"Vibration while playing",
value: haptic,
onChanged: (v) async {

await settings.setHapticEnabled(v);

setState(() {
haptic = v;
});

if (v) {
await HapticService.instance.medium();
}
},
),

const SizedBox(height: 18),

_buildActionButtons(),
],
),
),
),
),
),
);
}  // =======================================================
// HEADER
// =======================================================

Widget _buildHeader() {
return Row(
children: [
Container(
width: 64,
height: 64,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
colors: [
const Color(0xFF9C27B0).withValues(alpha: .28),
Colors.transparent,
],
),
),
child: const Icon(
Icons.settings_rounded,
color: Color(0xFF9C27B0),
size: 32,
),
),

const SizedBox(width: 18),

Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
"SETTINGS",
style: GoogleFonts.inter(
fontSize: 24,
fontWeight: FontWeight.w900,
color: Colors.white,
),
),
const SizedBox(height: 4),
Text(
"Customize your WordWar experience",
style: GoogleFonts.inter(
fontSize: 14,
fontWeight: FontWeight.w600,
color: AppTheme.textMuted,
),
),
],
),
),
],
);
}

// =======================================================
// SWITCH TILE
// =======================================================

Widget _buildSwitchTile({
required IconData icon,
required String title,
required String subtitle,
required bool value,
required ValueChanged<bool> onChanged,
}) {
return AnimatedContainer(
duration: const Duration(milliseconds: 250),
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: AppTheme.surfaceLight,
borderRadius: BorderRadius.circular(20),
border: Border.all(
color: value
? AppTheme.green.withValues(alpha: .35)
: AppTheme.border,
),
),
child: Row(
children: [
Container(
width: 48,
height: 48,
decoration: BoxDecoration(
color: value
? AppTheme.green.withValues(alpha: .15)
: AppTheme.grey.withValues(alpha: .12),
borderRadius: BorderRadius.circular(14),
),
child: Icon(
icon,
color: value
? AppTheme.green
: AppTheme.textMuted,
),
),

const SizedBox(width: 16),

Expanded(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(
title,
style: GoogleFonts.inter(
fontSize: 16,
fontWeight: FontWeight.w800,
color: Colors.white,
),
),
const SizedBox(height: 3),
Text(
subtitle,
style: GoogleFonts.inter(
fontSize: 12,
color: AppTheme.textMuted,
),
),
],
),
),

Switch(
value: value,
activeColor: AppTheme.green,
onChanged: onChanged,
),
],
),
);
}

// =======================================================
// ACTION BUTTONS
// =======================================================

Widget _buildActionButtons() {
return Column(
children: [

SizedBox(
width: double.infinity,
height: 54,
child: ElevatedButton.icon(
onPressed: () async {
await AudioService.instance.tap();
await HapticService.instance.medium();
},
icon: const Icon(Icons.play_arrow_rounded),
label: const Text(
"TEST SOUND & HAPTIC",
),
style: ElevatedButton.styleFrom(
backgroundColor: AppTheme.green,
foregroundColor: Colors.white,
elevation: 0,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(18),
),
),
),
),

const SizedBox(height: 12),

SizedBox(
width: double.infinity,
height: 52,
child: OutlinedButton.icon(
onPressed: () async {

await settings.resetAll();

await _load();

},
icon: const Icon(Icons.restart_alt),
label: const Text(
"RESET SETTINGS",
),
style: OutlinedButton.styleFrom(
foregroundColor: Colors.white70,
side: BorderSide(
color: AppTheme.border,
),
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(18),
),
),
),
),

const SizedBox(height: 22),

Container(
width: double.infinity,
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: AppTheme.surfaceLight,
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: AppTheme.border,
),
),
child: Column(
children: [

Text(
"WORDWAR",
style: GoogleFonts.inter(
fontWeight: FontWeight.w900,
fontSize: 18,
color: Colors.white,
),
),

const SizedBox(height: 6),

Text(
"Version 1.0.0",
style: GoogleFonts.inter(
color: AppTheme.textMuted,
),
),

const SizedBox(height: 10),

Text(
"Made with Flutter ❤",
style: GoogleFonts.inter(
fontSize: 13,
color: AppTheme.textMuted,
),
),
],
),
),
],
);
} }