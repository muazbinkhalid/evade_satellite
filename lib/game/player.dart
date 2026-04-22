import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent {
  bool isMoving = false;
  Color color = Colors.green;

  Player() {
    size = Vector2(50, 50);
    position = Vector2(50, 300); // start from left
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = color;

    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(12)),
      paint,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isMoving) {
      position.x += 140 * dt; // move right (smoother/faster)
    }

    // stop at edge AND stop moving
    if (position.x >= 300) {
      position.x = 300;
      isMoving = false; // 👈 important fix
    }
  }
}
