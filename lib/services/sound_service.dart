import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final _player = AudioPlayer();

  static Future<void> playBeep() async {
    try {
      await _player.play(AssetSource('sounds/beep.mp3'));
    } catch (_) {}
  }

  static Future<void> playSuccess() async {
    try {
      await _player.play(AssetSource('sounds/success.mp3'));
    } catch (_) {}
  }

  static Future<void> playFail() async {
    try {
      await _player.play(AssetSource('sounds/fail.mp3'));
    } catch (_) {}
  }
}
