import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/audio_service.dart';
import '../../services/haptic_service.dart';
import '../../theme/app_theme.dart';

class KeyboardWidget extends StatefulWidget {
  final Map<String, Color> keyColors;
  final ValueChanged<String> onKeyTap;

  const KeyboardWidget({
    super.key,
    required this.keyColors,
    required this.onKeyTap,
  });

  @override
  State<KeyboardWidget> createState() => _KeyboardWidgetState();
}

class _KeyboardWidgetState extends State<KeyboardWidget>
    with SingleTickerProviderStateMixin {

static const List<List<String>> _rows = [
["Q","W","E","R","T","Y","U","I","O","P"],
["A","S","D","F","G","H","J","K","L"],
["ENTER","Z","X","C","V","B","N","M","⌫"],
];

late final AnimationController _controller;

late final Animation<double> _fade;

late final Animation<Offset> _slide;

@override
void initState() {
super.initState();

_controller = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 280),
);

_fade = CurvedAnimation(
parent: _controller,
curve: Curves.easeOut,
);

_slide = Tween<Offset>(
begin: const Offset(0, 1),
end: Offset.zero,
).animate(
CurvedAnimation(
parent: _controller,
curve: Curves.easeOutBack,
),
);

_controller.forward();
}

@override
void dispose() {
_controller.dispose();
super.dispose();
}

Future<void> _press(String key) async {

if (key == "⌫") {
await AudioService.instance.delete();
await HapticService.instance.light();

widget.onKeyTap("←");

return;
}

await AudioService.instance.tap();
await HapticService.instance.selection();

widget.onKeyTap(key);
}

@override
Widget build(BuildContext context) {

final width = MediaQuery.of(context).size.width;

final normalWidth = (width - 44) / 10.8;

return SafeArea(
top: false,
child: FadeTransition(
opacity: _fade,
child: SlideTransition(
position: _slide,
child: ClipRRect(
borderRadius: const BorderRadius.vertical(
top: Radius.circular(30),
),
child: BackdropFilter(
filter: ImageFilter.blur(
sigmaX: 20,
sigmaY: 20,
),
child: Container(
padding: const EdgeInsets.fromLTRB(
12,
12,
12,
18,
),
decoration: BoxDecoration(
color: AppTheme.surface.withValues(alpha: .88),
borderRadius: const BorderRadius.vertical(
top: Radius.circular(30),
),
border: Border.all(
color: Colors.white.withValues(alpha: .06),
),
),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Container(
width: 46,
height: 5,
decoration: BoxDecoration(
color: AppTheme.border,
borderRadius: BorderRadius.circular(50),
),
),

const SizedBox(height: 14),
..._rows.map(
(row) => Padding(
padding: const EdgeInsets.only(bottom: 8),
child: Row(
mainAxisAlignment:
MainAxisAlignment.center,
children: row.map(
(key) {
final bool isEnter =
key == "ENTER";

final bool isDelete =
key == "⌫";

final double keyWidth =
isEnter || isDelete
? normalWidth * 1.7
: normalWidth;

final Color color =
widget.keyColors[key] ??
AppTheme.keyboard;

return Padding(
padding:
const EdgeInsets.symmetric(
horizontal: 2,
),
child: _buildKey(
key: key,
width: keyWidth,
color: color,
),
);
},
).toList(),
),
),
),
],
),
),
),
),
),
),
);
}

Widget _buildKey({
required String key,
required double width,
required Color color,
}) {
final bool colored =
color != AppTheme.keyboard;

return Material(
color: Colors.transparent,
child: InkWell(
borderRadius:
BorderRadius.circular(14),

onTap: () => _press(key),

child: AnimatedContainer(
duration:
const Duration(milliseconds: 160),

curve: Curves.easeOut,

width: width,

height: 50,

decoration: BoxDecoration(
color: color,

borderRadius:
BorderRadius.circular(14),

border: Border.all(
color: Colors.white.withValues(
alpha: colored ? .12 : .05,
),
),

boxShadow: [
BoxShadow(
color: Colors.black.withValues(
alpha: .35,
),
blurRadius: 8,
offset: const Offset(0, 3),
),

if (colored)
AppTheme.glowShadow(
color,
blur: 14,
),
],
),

child: Center(
  child: key == "⌫"
      ? const Icon(
    Icons.backspace_rounded,
    color: Colors.white,
    size: 22,
  )
      : Text(
    key,
    style: GoogleFonts.inter(
      fontSize:
      key == "ENTER" ? 12 : 16,
      fontWeight: FontWeight.w900,
      letterSpacing: .5,
      color: Colors.white,
    ),
  ),
),
),
),
);
}
}