import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:async';

void main() {
  runApp(CosmicCollectorApp());
}

class CosmicCollectorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cosmic Collector',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Color(0xFF0A0A0A),
      ),
      home: GameMenu(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameMenu extends StatefulWidget {
  @override
  _GameMenuState createState() => _GameMenuState();
}

class _GameMenuState extends State<GameMenu> with TickerProviderStateMixin {
  late AnimationController _starController;
  List<Star> stars = [];

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      duration: Duration(milliseconds: 50),
      vsync: this,
    )..repeat();

    // Create background stars
    for (int i = 0; i < 50; i++) {
      stars.add(Star());
    }

    _starController.addListener(() {
      setState(() {
        for (var star in stars) {
          star.update();
        }
      });
    });
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated star background
          CustomPaint(
            painter: StarPainter(stars),
            size: Size.infinite,
          ),
          // Menu content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Game title with glow effect
                Container(
                  child: Text(
                    'COSMIC\nCOLLECTOR',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: Colors.purple,
                          offset: Offset(0, 0),
                        ),
                        Shadow(
                          blurRadius: 40,
                          color: Colors.blue,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 60),
                // Play button
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => GameScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'START MISSION',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // Instructions button
                ElevatedButton(
                  onPressed: () {
                    _showInstructions(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'HOW TO PLAY',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFF1A1A2E),
          title: Text(
            'Mission Briefing',
            style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🚀 Drag your spaceship to move', style: TextStyle(color: Colors.white)),
              SizedBox(height: 8),
              Text('⭐ Collect stardust for points', style: TextStyle(color: Colors.white)),
              SizedBox(height: 8),
              Text('☄️ Avoid asteroids at all costs!', style: TextStyle(color: Colors.white)),
              SizedBox(height: 8),
              Text('🎯 Survive as long as possible', style: TextStyle(color: Colors.white)),
              SizedBox(height: 8),
              Text('⚡ Collect power-ups for bonuses', style: TextStyle(color: Colors.white)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('UNDERSTOOD', style: TextStyle(color: Colors.purple)),
            ),
          ],
        );
      },
    );
  }
}

class Star {
  late double x, y, speed, opacity;

  Star() {
    x = Random().nextDouble() * 400;
    y = Random().nextDouble() * 800;
    speed = Random().nextDouble() * 2 + 0.5;
    opacity = Random().nextDouble() * 0.8 + 0.2;
  }

  void update() {
    y += speed;
    if (y > 800) {
      y = -10;
      x = Random().nextDouble() * 400;
    }
  }
}

class StarPainter extends CustomPainter {
  final List<Star> stars;

  StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (var star in stars) {
      paint.color = Colors.white.withOpacity(star.opacity);
      canvas.drawCircle(Offset(star.x, star.y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late Timer gameTimer;
  late AnimationController _explosionController;

  // Game state
  double playerX = 200;
  double playerY = 600;
  int score = 0;
  int lives = 3;
  bool gameOver = false;
  bool showExplosion = false;

  // Game objects
  List<GameObject> stardust = [];
  List<GameObject> asteroids = [];
  List<GameObject> powerUps = [];
  List<Star> backgroundStars = [];

  // Difficulty
  double asteroidSpeed = 3;
  double stardustSpeed = 2;
  int spawnRate = 0;

  @override
  void initState() {
    super.initState();

    _explosionController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );

    // Initialize background stars
    for (int i = 0; i < 100; i++) {
      backgroundStars.add(Star());
    }

    startGame();
  }

  void startGame() {
    gameTimer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (!gameOver) {
        updateGame();
      }
    });
  }

  void updateGame() {
    setState(() {
      spawnRate++;

      // Update background stars
      for (var star in backgroundStars) {
        star.update();
      }

      // Spawn stardust
      if (spawnRate % 30 == 0) {
        stardust.add(GameObject(
          x: Random().nextDouble() * 350,
          y: -20,
          type: ObjectType.stardust,
        ));
      }

      // Spawn asteroids
      if (spawnRate % 50 == 0) {
        asteroids.add(GameObject(
          x: Random().nextDouble() * 350,
          y: -20,
          type: ObjectType.asteroid,
        ));
      }

      // Spawn power-ups occasionally
      if (spawnRate % 200 == 0) {
        powerUps.add(GameObject(
          x: Random().nextDouble() * 350,
          y: -20,
          type: ObjectType.powerUp,
        ));
      }

      // Update stardust
      stardust.removeWhere((star) {
        star.y += stardustSpeed;

        // Check collision with player
        if (_checkCollision(star, playerX, playerY)) {
          score += 10;
          HapticFeedback.lightImpact();
          return true;
        }

        return star.y > 800;
      });

      // Update asteroids
      asteroids.removeWhere((asteroid) {
        asteroid.y += asteroidSpeed;

        // Check collision with player
        if (_checkCollision(asteroid, playerX, playerY)) {
          _playerHit();
          return true;
        }

        return asteroid.y > 800;
      });

      // Update power-ups
      powerUps.removeWhere((powerUp) {
        powerUp.y += stardustSpeed;

        // Check collision with player
        if (_checkCollision(powerUp, playerX, playerY)) {
          _collectPowerUp();
          return true;
        }

        return powerUp.y > 800;
      });

      // Increase difficulty over time
      if (spawnRate % 500 == 0) {
        asteroidSpeed += 0.5;
        stardustSpeed += 0.2;
      }
    });
  }

  bool _checkCollision(GameObject object, double px, double py) {
    double distance = sqrt(pow(object.x - px, 2) + pow(object.y - py, 2));
    return distance < 30;
  }

  void _playerHit() {
    lives--;
    HapticFeedback.heavyImpact();

    // Show explosion effect
    showExplosion = true;
    _explosionController.forward().then((_) {
      showExplosion = false;
      _explosionController.reset();
    });

    if (lives <= 0) {
      gameOver = true;
      gameTimer.cancel();
      _showGameOverDialog();
    }
  }

  void _collectPowerUp() {
    score += 50;
    lives = min(lives + 1, 5); // Max 5 lives
    HapticFeedback.mediumImpact();
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFF1A1A2E),
          title: Text(
            'Mission Failed',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Final Score: $score',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
              SizedBox(height: 10),
              Text(
                _getScoreMessage(score),
                style: TextStyle(color: Colors.purple),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _restartGame();
              },
              child: Text('RETRY MISSION', style: TextStyle(color: Colors.purple)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text('RETURN TO BASE', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  String _getScoreMessage(int score) {
    if (score < 100) return "Rookie pilot! Keep training!";
    if (score < 300) return "Good job, cadet!";
    if (score < 500) return "Excellent piloting skills!";
    if (score < 1000) return "Master of the cosmos!";
    return "Legendary space explorer!";
  }

  void _restartGame() {
    setState(() {
      playerX = 200;
      playerY = 600;
      score = 0;
      lives = 3;
      gameOver = false;
      showExplosion = false;
      stardust.clear();
      asteroids.clear();
      powerUps.clear();
      asteroidSpeed = 3;
      stardustSpeed = 2;
      spawnRate = 0;
    });
    startGame();
  }

  @override
  void dispose() {
    gameTimer.cancel();
    _explosionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A0A2E), Color(0xFF000000)],
              ),
            ),
          ),

          // Background stars
          CustomPaint(
            painter: StarPainter(backgroundStars),
            size: Size.infinite,
          ),

          // Game area
          GestureDetector(
            onPanUpdate: (details) {
              if (!gameOver) {
                setState(() {
                  playerX = details.localPosition.dx.clamp(25.0, 375.0);
                  playerY = details.localPosition.dy.clamp(50.0, 750.0);
                });
              }
            },
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                children: [
                  // Stardust
                  ...stardust.map((star) => Positioned(
                    left: star.x,
                    top: star.y,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.yellow,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.yellow.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  )),

                  // Asteroids
                  ...asteroids.map((asteroid) => Positioned(
                    left: asteroid.x,
                    top: asteroid.y,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  )),

                  // Power-ups
                  ...powerUps.map((powerUp) => Positioned(
                    left: powerUp.x,
                    top: powerUp.y,
                    child: Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.favorite,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  )),

                  // Player spaceship
                  Positioned(
                    left: playerX - 25,
                    top: playerY - 25,
                    child: Container(
                      width: 50,
                      height: 50,
                      child: CustomPaint(
                        painter: SpaceshipPainter(),
                      ),
                    ),
                  ),

                  // Explosion effect
                  if (showExplosion)
                    Positioned(
                      left: playerX - 50,
                      top: playerY - 50,
                      child: AnimatedBuilder(
                        animation: _explosionController,
                        builder: (context, child) {
                          return Container(
                            width: 100 * _explosionController.value,
                            height: 100 * _explosionController.value,
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.7 - _explosionController.value * 0.7),
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // UI Overlay
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Score
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Score: $score',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Lives
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Lives: ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ...List.generate(lives, (index) => Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 20,
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Pause button
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: Icon(
                Icons.pause,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GameObject {
  double x, y;
  ObjectType type;

  GameObject({required this.x, required this.y, required this.type});
}

enum ObjectType { stardust, asteroid, powerUp }

class SpaceshipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Main body
    paint.color = Colors.cyan;
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width * 0.2, size.height * 0.8);
    path.lineTo(size.width / 2, size.height * 0.6);
    path.lineTo(size.width * 0.8, size.height * 0.8);
    path.close();
    canvas.drawPath(path, paint);

    // Cockpit
    paint.color = Colors.white;
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.3), 8, paint);

    // Engines (glow effect)
    paint.color = Colors.blue.withOpacity(0.7);
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.9), 4, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.9), 4, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}