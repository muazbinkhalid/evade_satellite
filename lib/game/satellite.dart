import 'dart:async' as async;
import 'dart:math';
import 'package:flame/components.dart';
import '../services/sound_service.dart';

class Satellite extends Component {
  bool isWatching = false;

  double interval = 2.0; // approximate baseline for randomness
  final Random _rand = Random();

  @override
  Future<void> onLoad() async {
    _scheduleNextScan();
  }

  void _scheduleNextScan() {
    // pick a random delay around interval (between interval*0.6 and interval*1.6 seconds)
    final jitter = (0.6 + _rand.nextDouble() * 1.0);
    final delayMs = (interval * jitter * 1000).toInt();

    async.Timer(Duration(milliseconds: delayMs), () async {
      // start the global watch period (whole-screen red zone)
      isWatching = true;
      SoundService.playBeep();

      // watch duration random (400-1200ms)
      final watchMs = 400 + _rand.nextInt(800);
      await Future.delayed(Duration(milliseconds: watchMs));

      isWatching = false;

      // increase difficulty faster so scans become more frequent over time
      if (interval > 0.4) {
        interval -= 0.12;
      }

      // schedule the next randomized scan
      _scheduleNextScan();
    });
  }
}
