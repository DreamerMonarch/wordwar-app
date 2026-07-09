import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// =======================================================
/// WORDWAR THEME
/// Centralized colors, typography, spacing and animations.
/// Flutter 3.35+ compatible.
/// =======================================================

class AppTheme {
AppTheme._();

// =====================================================
// COLORS
// =====================================================

/// Background
static const Color bgDark = Color(0xFF0A0A0F);
static const Color surface = Color(0xFF16161D);
static const Color surfaceLight = Color(0xFF1E1E28);
static const Color border = Color(0xFF2A2A34);

/// Word Colors
static const Color green = Color(0xFF6AAA64);
static const Color yellow = Color(0xFFC9B458);
static const Color grey = Color(0xFF787C7E);

/// Extra UI Colors
static const Color success = Color(0xFF34C759);
static const Color warning = Color(0xFFFFCC00);
static const Color danger = Color(0xFFFF453A);
static const Color error = Color(0xFFE35D6A);

/// Text
static const Color textPrimary = Colors.white;
static const Color textSecondary = Color(0xFFB7B7C3);
static const Color textMuted = Color(0xFF7D7D8C);

/// Icons
static const Color icon = Color(0xFFCACAD5);
static const Color iconDisabled = Color(0xFF6F6F7A);

/// Keyboard
static const Color keyboard = Color(0xFF2C2F36);
static const Color keyPressed = Color(0xFF4A4A55);

/// Tiles
static const Color tileBg = Color(0xFF1C1C24);

// =====================================================
// GRADIENTS
// =====================================================

static const LinearGradient logoGradient = LinearGradient(
colors: [
Color(0xFF9C27B0),
Color(0xFF6AAA64),
],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
);

static const LinearGradient buttonGradient = LinearGradient(
colors: [
Color(0xFF6AAA64),
Color(0xFF538D4E),
],
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
);

static LinearGradient glassGradient = LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Colors.white.withValues(alpha: 0.06),
Colors.white.withValues(alpha: 0.02),
],
);

// =====================================================
// TYPOGRAPHY
// =====================================================

static TextStyle get displayLarge => GoogleFonts.inter(
fontSize: 52,
fontWeight: FontWeight.w900,
letterSpacing: 3,
height: 1,
);

static TextStyle get titleLarge => GoogleFonts.inter(
fontSize: 30,
fontWeight: FontWeight.w900,
);

static TextStyle get titleMedium => GoogleFonts.inter(
fontSize: 22,
fontWeight: FontWeight.w900,
letterSpacing: 1.5,
);

static TextStyle get bodyLarge => GoogleFonts.inter(
fontSize: 17,
fontWeight: FontWeight.w800,
letterSpacing: 1.1,
);

static TextStyle get bodyMedium => GoogleFonts.inter(
fontSize: 15,
fontWeight: FontWeight.w700,
);

static TextStyle get bodySmall => GoogleFonts.inter(
fontSize: 13,
fontWeight: FontWeight.w600,
);

static TextStyle get labelSmall => GoogleFonts.inter(
fontSize: 11,
fontWeight: FontWeight.w800,
letterSpacing: 2,
);

// =====================================================
// SPACING
// =====================================================

static const double spacingXS = 4;
static const double spacingS = 8;
static const double spacingM = 16;
static const double spacingL = 24;
static const double spacingXL = 32;
static const double spacingXXL = 48;

// =====================================================
// BORDER RADIUS
// =====================================================

static const double radiusS = 8;
static const double radiusM = 12;
static const double radiusL = 16;
static const double radiusXL = 22;
static const double radiusXXL = 32;

// =====================================================
// GAME CONSTANTS
// =====================================================

static const int maxAttempts = 7;

static const List<int> wordLengths = [
5,
6,
7,
];

// =====================================================
// TILE
// =====================================================

static const double tileGap = 6;
static const double tileBorder = 2;

// =====================================================
// KEYBOARD
// =====================================================

static const double keyHeight = 56;
static const double keyWidth = 42;
static const double specialKeyWidth = 72;

// =====================================================
// DIALOG
// =====================================================

static const double dialogRadius = 28;

// =====================================================
// ANIMATIONS
// =====================================================

static const Duration fastAnimation =
Duration(milliseconds: 120);

static const Duration normalAnimation =
Duration(milliseconds: 220);

static const Duration slowAnimation =
Duration(milliseconds: 350);

static const Duration flipAnimation =
Duration(milliseconds: 500);

// =====================================================
// THEME DATA
// =====================================================

static ThemeData get darkTheme {
return ThemeData(
brightness: Brightness.dark,
scaffoldBackgroundColor: bgDark,
primaryColor: green,

colorScheme: const ColorScheme.dark(
primary: green,
secondary: yellow,
surface: surface,
error: error,
),

textTheme: GoogleFonts.interTextTheme(),

appBarTheme: const AppBarTheme(
backgroundColor: Colors.transparent,
elevation: 0,
centerTitle: true,
),

dividerColor: border,

splashColor: Colors.transparent,
highlightColor: Colors.transparent,

useMaterial3: true,
);
}

  // =====================================================
  // DECORATIONS
  // =====================================================

  static BoxDecoration get cardDecoration => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radiusXL),
    border: Border.all(
      color: border,
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.40),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration get glassDecoration => BoxDecoration(
    borderRadius: BorderRadius.circular(radiusXL),
    gradient: glassGradient,
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.08),
      width: 1.5,
    ),
  );

  static BoxDecoration tileDecoration(
      Color color, {
        bool isActive = false,
      }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radiusM),
      border: Border.all(
        color: isActive
            ? green.withValues(alpha: 0.65)
            : color == tileBg
            ? border
            : Colors.transparent,
        width: isActive ? 2.5 : 1.5,
      ),
      boxShadow: [
        if (isActive) glowShadow(green, blur: 16),
        if (color != tileBg &&
            color != surface &&
            color != Colors.transparent)
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
      ],
    );
  }

  static BoxDecoration keyDecoration(
      Color color, {
        bool pressed = false,
      }) {
    return BoxDecoration(
      color: pressed ? keyPressed : color,
      borderRadius: BorderRadius.circular(radiusM),
      border: Border.all(
        color: border,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  // =====================================================
  // SHADOWS
  // =====================================================

  static BoxShadow glowShadow(
      Color color, {
        double blur = 24,
      }) {
    return BoxShadow(
      color: color.withValues(alpha: 0.35),
      blurRadius: blur,
      spreadRadius: 0,
    );
  }

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.45),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
  ];

  // =====================================================
  // HELPERS
  // =====================================================

  static Color keyboardColor(Color? color) {
    return color ?? keyboard;
  }

  static Color tileColor(Color? color) {
    return color ?? tileBg;
  }

  static BorderRadius get defaultRadius =>
      BorderRadius.circular(radiusL);

  static BorderRadius get largeRadius =>
      BorderRadius.circular(radiusXL);

  static BorderRadius get dialogBorderRadius =>
      BorderRadius.circular(dialogRadius);

  static EdgeInsets get screenPadding =>
      const EdgeInsets.symmetric(
        horizontal: spacingL,
        vertical: spacingM,
      );

  static EdgeInsets get cardPadding =>
      const EdgeInsets.all(spacingL);

  static EdgeInsets get buttonPadding =>
      const EdgeInsets.symmetric(
        horizontal: spacingL,
        vertical: spacingM,
      );

  static SizedBox verticalSpace(double value) =>
      SizedBox(height: value);

  static SizedBox horizontalSpace(double value) =>
      SizedBox(width: value);
}