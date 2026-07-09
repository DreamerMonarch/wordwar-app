import 'package:flutter/services.dart';
import 'settings_service.dart';

/// =======================================================
/// WORDWAR HAPTIC SERVICE
/// Handles all haptic feedback.
/// =======================================================

class HapticService {
  HapticService._();

  static final HapticService instance = HapticService._();

  final SettingsService _settings = SettingsService.instance;

  // =====================================================
  // SETTINGS
  // =====================================================

  Future<bool> get _enabled async =>
      await _settings.isHapticEnabled();

  // =====================================================
  // BASIC HAPTICS
  // =====================================================

  Future<void> selection() async {
    if (!await _enabled) return;
    HapticFeedback.selectionClick();
  }

  Future<void> light() async {
    if (!await _enabled) return;
    HapticFeedback.lightImpact();
  }

  Future<void> medium() async {
    if (!await _enabled) return;
    HapticFeedback.mediumImpact();
  }

  Future<void> heavy() async {
    if (!await _enabled) return;
    HapticFeedback.heavyImpact();
  }

  Future<void> vibrate() async {
    if (!await _enabled) return;
    HapticFeedback.vibrate();
  }

  // =====================================================
  // GAME EVENTS
  // =====================================================

  /// Letter typed
  Future<void> onKeyPress() async => selection();

  /// Delete key
  Future<void> onDelete() async => light();

  /// Invalid word
  Future<void> onInvalidWord() async => heavy();

  /// Tile flip
  Future<void> onReveal() async => light();

  /// Correct word
  Future<void> onWin() async => heavy();

  /// Game over
  Future<void> onLose() async => medium();

  // =====================================================
  // UI EVENTS
  // =====================================================

  Future<void> onButtonPress() async => medium();

  Future<void> onNavigation() async => light();

  Future<void> onTileTap() async => selection();

  Future<void> onMenuOpen() async => light();

  Future<void> onMenuClose() async => light();

  Future<void> onSettingChanged() async => selection();

  Future<void> onRefresh() async => medium();
}