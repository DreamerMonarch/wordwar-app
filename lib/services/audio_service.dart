import 'package:audioplayers/audioplayers.dart';
import 'settings_service.dart';

/// =======================================================
/// WORDWAR AUDIO SERVICE
/// Handles all sound effects.
/// =======================================================

class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.0);

  final SettingsService _settings = SettingsService.instance;

  // =====================================================
  // INTERNAL PLAYER
  // =====================================================

  Future<void> _play(String sound) async {
    if (!await _settings.isSoundEnabled()) return;

    try {
      await _player.stop();

      await _player.play(
        AssetSource('sounds/$sound.mp3'),
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      // Ignore missing sound files during development
    }
  }

  // =====================================================
  // GAME SOUNDS
  // =====================================================

  /// Keyboard tap
  Future<void> tap() async => _play('tap');

  /// Delete key
  Future<void> delete() async => _play('delete');

  /// Invalid word
  Future<void> invalid() async => _play('invalid');

  /// Tile reveal
  Future<void> reveal() async => _play('reveal');

  /// Correct answer
  Future<void> win() async => _play('win');

  /// Game over
  Future<void> lose() async => _play('lose');

  // =====================================================
  // CONTROLS
  // =====================================================

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  // =====================================================
  // CLEANUP
  // =====================================================

  Future<void> dispose() async {
    await _player.dispose();
  }
}