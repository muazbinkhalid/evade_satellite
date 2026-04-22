import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'player.dart';
import 'satellite.dart';

class MyGame extends FlameGame with TapCallbacks, ChangeNotifier {
  late Player player;
  late Satellite satellite;

  bool isGameOver = false;
  double score = 0;
  int clears = 0; // how many times player cleared the screen

  @override
  Color backgroundColor() => const Color(0xFF000000);

  @override
  Future<void> onLoad() async {
    player = Player();
    satellite = Satellite();

    add(player);
    add(satellite);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // score is awarded when the player clears the screen (handled below)

    // Update player color based on satellite watching
    player.color = satellite.isWatching ? Colors.red : Colors.green;

    // If the satellite is watching (global red zone) and the player moves -> game over
    if (!isGameOver && satellite.isWatching && player.isMoving) {
      isGameOver = true;
      player.isMoving = false;
    }

    // Reached end / success: reset player and add a small bonus
    if (!isGameOver && player.position.x >= 300) {
      // reached right edge -> count a clear
      clears += 1;

      // reset player to start
      player.position.x = 50;
      player.isMoving = false;
    }

    // Notify UI listeners so the Flutter widgets can rebuild
    notifyListeners();
  }

  /// Reset the game to initial simple state
  void restart() {
    isGameOver = false;
    score = 0;
    clears = 0;
    player.position = Vector2(50, player.position.y);
    player.isMoving = false;
    notifyListeners();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // subtle background grid
    final gridPaint = Paint()
      ..color = const Color.fromARGB(30, 255, 255, 255)
      ..strokeWidth = 1;

    for (double i = 0; i < size.x; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.y), gridPaint);
    }

    for (double j = 0; j < size.y; j += 40) {
      canvas.drawLine(Offset(0, j), Offset(size.x, j), gridPaint);
    }

    // screen glow when satellite is watching
    if (satellite.isWatching) {
      final paint = Paint()..color = const Color.fromARGB(80, 255, 0, 0);
      canvas.drawRect(size.toRect(), paint);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!isGameOver) {
      player.isMoving = true;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    player.isMoving = false;
  }
}
