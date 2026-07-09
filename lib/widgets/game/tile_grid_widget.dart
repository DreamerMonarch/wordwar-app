import 'package:flutter/material.dart';

import '../../services/game_service.dart';
import '../../theme/app_theme.dart';
import 'tile_widget.dart';

class TileGridWidget extends StatefulWidget {
  final GameService game;
  final VoidCallback? onTileTap;

  const TileGridWidget({
    super.key,
    required this.game,
    this.onTileTap,
  });

  @override
  State<TileGridWidget> createState() =>
      _TileGridWidgetState();
}

class _TileGridWidgetState
    extends State<TileGridWidget>
    with SingleTickerProviderStateMixin {

late final AnimationController controller;

late final Animation<double> fade;

late final Animation<double> scale;

@override
void initState() {
super.initState();

controller = AnimationController(
vsync: this,
duration: const Duration(
milliseconds: 450,
),
);

fade = CurvedAnimation(
parent: controller,
curve: Curves.easeOut,
);

scale = Tween<double>(
begin: .96,
end: 1,
).animate(
CurvedAnimation(
parent: controller,
curve: Curves.easeOutBack,
),
);

controller.forward();
}

@override
void dispose() {
controller.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {

return LayoutBuilder(
builder: (context, constraints) {

const padding = 24.0;

const spacing = 8.0;

final availableWidth =
constraints.maxWidth -
(padding * 2);

final tileSize =
(availableWidth -
(spacing *
(widget.game.wordLength - 1))) /
widget.game.wordLength;

return FadeTransition(
opacity: fade,
child: ScaleTransition(
scale: scale,
child: Padding(
padding:
const EdgeInsets.symmetric(
horizontal: padding,
),

child: Column(
mainAxisSize:
MainAxisSize.min,

children: List.generate(
widget.game.maxAttempts,
(row) {

return Padding(
padding: EdgeInsets.only(
bottom: row ==
widget.game.maxAttempts -
1
? 0
: spacing,
),

child: Row(
mainAxisAlignment:
MainAxisAlignment.center,

children: List.generate(
widget.game.wordLength,
(col) {                            final letter =
widget.game.getLetterAt(
  row,
  col,
);

final color =
widget.game.getColorAt(
  row,
  col,
);

final isActive =
    row ==
        widget.game.currentRow &&
        col ==
            widget.game
                .currentRowLength &&
        !widget.game.gameOver;

final isFilled =
    letter.isNotEmpty;

return Padding(
  padding: EdgeInsets.only(
    right: col ==
        widget.game.wordLength -
            1
        ? 0
        : spacing,
  ),
  child: AnimatedContainer(
    duration: const Duration(
      milliseconds: 180,
    ),
    curve: Curves.easeOutCubic,
    child: TileWidget(
      letter: letter,
      color: color,
      size: tileSize,
      isActive: isActive,
      isFilled: isFilled,
      animate: true,
      onTap: row ==
          widget.game.currentRow &&
          !widget.game.gameOver
          ? widget.onTileTap
          : null,
    ),
  ),
);
},
),
),
);
},
),
),
),
),
);
},
);
}
}