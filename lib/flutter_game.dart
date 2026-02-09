import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

void main() => runApp(GameWidget(game: FlappyGame()));

class FlappyGame extends FlameGame with TapCallbacks {
  // assets
  ui.Image? backgroundImage;
  ui.Image? planeImage;
  ui.Image? pipeImage;

  // bird
  double birdY = 300;
  double velocity = 0;
  final double gravity = 900;
  final double jumpForce = -300;
  final double birdWidth = 200;  // Width of plane
  final double birdHeight = 80;  // Height of plane
  final double birdX = 80;       // X position of plane

  // pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;
  final double pipeWidth = 80;
  
  int score = 0;
  bool gameOver = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Load all images
    backgroundImage = await images.load('background.png');
    planeImage = await images.load('plane.png');
    pipeImage = await images.load('full-pipe.png');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameOver) return;

    velocity += gravity * dt;
    birdY += velocity * dt;

    pipeX -= 500 * dt;
    if (pipeX < -pipeWidth) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 300 + 50;
      score++;
    }

    // Calculate nose position (front of the plane)
    double noseX = birdX + birdWidth;  // Nose is at the right edge of plane
    double noseY = birdY + birdHeight / 2;  // Center vertically
    
    // Hitbox dimensions (smaller box at the nose)
    double hitboxWidth = 160;   // Width of hitbox at nose
    double hitboxHeight = 1;  // Height of hitbox
    
    // Check collision with top and bottom bounds
    if (birdY < 0 || birdY > size.y - birdHeight) {
      if (!gameOver) {
        gameOver = true;
        print('Hit ground/ceiling!'); // Debug message instead of sound
      }
    }

    // Check collision with pipes
    if (noseX > pipeX && noseX - hitboxWidth < pipeX + pipeWidth) {
      if (noseY - hitboxHeight / 2 < pipeHeight || 
          noseY + hitboxHeight / 2 > pipeHeight + pipeGap) {
        if (!gameOver) {
          gameOver = true;
          print('Hit pipe!'); // Debug message instead of sound
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw background image
    if (backgroundImage != null) {
      canvas.drawImageRect(
        backgroundImage!,
        Rect.fromLTWH(
          0,
          0,
          backgroundImage!.width.toDouble(),
          backgroundImage!.height.toDouble(),
        ),
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint(),
      );
    } else {
      // Fallback background color
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Colors.blueAccent,
      );
    }

    // Draw pipes using pipe image
    if (pipeImage != null) {
      // Top pipe (flipped upside down)
      canvas.save();
      canvas.translate(pipeX + pipeWidth / 2, pipeHeight / 2);
      canvas.scale(1, -1); // Flip vertically for top pipe
      canvas.translate(-(pipeX + pipeWidth / 2), -(pipeHeight / 2));
      canvas.drawImageRect(
        pipeImage!,
        Rect.fromLTWH(
          0,
          0,
          pipeImage!.width.toDouble(),
          pipeImage!.height.toDouble(),
        ),
        Rect.fromLTWH(pipeX, 0, pipeWidth, pipeHeight),
        Paint(),
      );
      canvas.restore();

      // Bottom pipe (normal)
      canvas.drawImageRect(
        pipeImage!,
        Rect.fromLTWH(
          0,
          0,
          pipeImage!.width.toDouble(),
          pipeImage!.height.toDouble(),
        ),
        Rect.fromLTWH(
          pipeX,
          pipeHeight + pipeGap,
          pipeWidth,
          size.y - (pipeHeight + pipeGap),
        ),
        Paint(),
      );
    } else {
      // Fallback green rectangles
      canvas.drawRect(
        Rect.fromLTWH(pipeX, 0, pipeWidth, pipeHeight),
        Paint()..color = Colors.green,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          pipeX,
          pipeHeight + pipeGap,
          pipeWidth,
          size.y,
        ),
        Paint()..color = Colors.green,
      );
    }

    // Draw bird (plane) image
    if (planeImage != null) {
      canvas.drawImageRect(
        planeImage!,
        Rect.fromLTWH(
          0,
          0,
          planeImage!.width.toDouble(),
          planeImage!.height.toDouble(),
        ),
        Rect.fromLTWH(birdX, birdY, birdWidth, birdHeight),
        Paint(),
      );
    }

    _drawText(canvas, 'Score: $score', 20, 20);

    if (gameOver) {
      _drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      _drawText(
          canvas, 'Tap to Restart', size.x / 2 - 110, size.y / 2 + 40);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameOver) {
      resetGame();
    } else {
      velocity = jumpForce;
    }
  }

  void resetGame() {
    birdY = 300;
    velocity = 0;
    pipeX = size.x;
    score = 0;
    gameOver = false;
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}