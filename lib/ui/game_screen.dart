import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/my_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late MyGame game;
  // simple opacity toggles for celebratory messages
  double _msgOpacity = 0.0;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  void _updateMsgOpacity() {
    if (game.clears >= 1) {
      _msgOpacity = 1.0;
      _pulseController.repeat(reverse: true);
    } else {
      _msgOpacity = 0.0;
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  @override
  void initState() {
    super.initState();
    game = MyGame();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _pulseAnim = Tween<double>(begin: 0.96, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),

          // PROGRESS BAR
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: AnimatedBuilder(
              animation: game,
              builder: (context, _) {
                double progress = game.player.position.x / 300;
                final progressClamped = progress.clamp(0.0, 1.0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Progress",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progressClamped,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.greenAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // SCORE
          Positioned(
            top: 70,
            left: 20,
            child: AnimatedBuilder(
              animation: game,
              builder: (context, _) {
                return Text(
                  "Score: ${game.score.toInt()}",
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),

          // TASKS / OBJECTIVES
          Positioned(
            top: 120,
            left: 20,
            child: AnimatedBuilder(
              animation: game,
              builder: (context, _) {
                final c = game.clears;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          c >= 1
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: c >= 1 ? Colors.greenAccent : Colors.white24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Clear screen once',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          c >= 2
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: c >= 2 ? Colors.greenAccent : Colors.white24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Clear screen twice',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          // GAME OVER UI (listening to game ChangeNotifier)
          AnimatedBuilder(
            animation: game,
            builder: (context, _) {
              if (!game.isGameOver) return const SizedBox();

              // determine game over message based on how many clears happened before
              String goMsg = 'CHUSS PLAYER';
              if (game.clears >= 1) goMsg = 'CHAL NIKAL';

              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.08).animate(
                        CurvedAnimation(
                          parent: _pulseController,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromRGBO(0, 0, 0, 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          goMsg,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () {
                        // restart using game.restart() so we keep references
                        setState(() {
                          game.restart();
                        });
                      },
                      child: const Text("Restart"),
                    ),
                  ],
                ),
              );
            },
          ),

          // Celebratory / milestone message
          AnimatedBuilder(
            animation: game,
            builder: (context, _) {
              // update local opacity state
              _updateMsgOpacity();

              String message = '';
              if (game.clears >= 2) {
                message = 'YAYAYA';
              } else if (game.clears == 1) {
                message = 'OK HO GYA';
              }

              return IgnorePointer(
                ignoring: true,
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 400),
                    opacity: _msgOpacity,
                    child: message.isEmpty
                        ? const SizedBox()
                        : ScaleTransition(
                            scale: _pulseAnim,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 18,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00C6FF),
                                    Color(0xFF0072FF),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromRGBO(0, 0, 0, 0.35),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Text(
                                message,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              );
            },
          ),

          // Bottom banner: JEET KAY DEKHA
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: IgnorePointer(
              ignoring: true,
              child: AnimatedBuilder(
                animation: game,
                builder: (context, _) {
                  return Center(
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.85, end: 1.0).animate(
                        CurvedAnimation(
                          parent: _pulseController,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.995, end: 1.01).animate(
                          CurvedAnimation(
                            parent: _pulseController,
                            curve: Curves.easeInOut,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(0, 0, 0, 0.45),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 255, 255, 0.06),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromRGBO(0, 0, 0, 0.25),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.emoji_events, color: Colors.amber),
                              SizedBox(width: 12),
                              Text(
                                'JEET KAY DEKHA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
