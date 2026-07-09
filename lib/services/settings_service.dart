import 'package:shared_preferences/shared_preferences.dart';

/// =======================================================
/// WORDWAR SETTINGS SERVICE
/// Stores and retrieves all user preferences.
/// =======================================================

class SettingsService {
  SettingsService._();

  static final SettingsService instance = SettingsService._();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _storage async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // =====================================================
  // KEYS
  // =====================================================

  static const String _soundKey = 'sound_enabled';
  static const String _hapticKey = 'haptic_enabled';
  static const String _animationKey = 'animations_enabled';
  static const String _darkThemeKey = 'dark_theme';
  static const String _floatingKeyboardKey = 'floating_keyboard';

  // =====================================================
  // SOUND
  // =====================================================

  Future<bool> isSoundEnabled() async {
    final prefs = await _storage;
    return prefs.getBool(_soundKey) ?? true;
  }

  Future<void> setSoundEnabled(bool value) async {
    final prefs = await _storage;
    await prefs.setBool(_soundKey, value);
  }

  // =====================================================
  // HAPTICS
  // =====================================================

  Future<bool> isHapticEnabled() async {
    final prefs = await _storage;
    return prefs.getBool(_hapticKey) ?? true;
  }

  Future<void> setHapticEnabled(bool value) async {
    final prefs = await _storage;
    await prefs.setBool(_hapticKey, value);
  }

  // =====================================================
  // ANIMATIONS
  // =====================================================

  Future<bool> isAnimationsEnabled() async {
    final prefs = await _storage;
    return prefs.getBool(_animationKey) ?? true;
  }

  Future<void> setAnimationsEnabled(bool value) async {
    final prefs = await _storage;
    await prefs.setBool(_animationKey, value);
  }

  // =====================================================
  // DARK THEME
  // =====================================================

  Future<bool> isDarkTheme() async {
    final prefs = await _storage;
    return prefs.getBool(_darkThemeKey) ?? true;
  }

  Future<void> setDarkTheme(bool value) async {
    final prefs = await _storage;
    await prefs.setBool(_darkThemeKey, value);
  }

  // =====================================================
  // FLOATING KEYBOARD
  // =====================================================

  Future<bool> isFloatingKeyboardEnabled() async {
    final prefs = await _storage;
    return prefs.getBool(_floatingKeyboardKey) ?? true;
  }

  Future<void> setFloatingKeyboardEnabled(bool value) async {
    final prefs = await _storage;
    await prefs.setBool(_floatingKeyboardKey, value);
  }

  // =====================================================
  // ALL SETTINGS
  // =====================================================

  Future<Map<String, dynamic>> getAllSettings() async {
    return {
      'sound': await isSoundEnabled(),
      'haptic': await isHapticEnabled(),
      'animations': await isAnimationsEnabled(),
      'darkTheme': await isDarkTheme(),
      'floatingKeyboard': await isFloatingKeyboardEnabled(),
    };
  }

  // =====================================================
  // RESET
  // =====================================================

  Future<void> resetAll() async {
    final prefs = await _storage;

    await prefs.remove(_soundKey);
    await prefs.remove(_hapticKey);
    await prefs.remove(_animationKey);
    await prefs.remove(_darkThemeKey);
    await prefs.remove(_floatingKeyboardKey);
  }
}