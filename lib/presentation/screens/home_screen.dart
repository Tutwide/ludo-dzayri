import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ludo_game/presentation/screens/mode_select_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _bgController;
  late final AnimationController _logoController;
  late final AnimationController _floatController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoRotate;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
    _logoController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..forward();
    _floatController = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    _logoScale = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));
    _logoRotate = Tween(begin: -0.1, end: 0.1).animate(
        CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bgController.dispose();
    _logoController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(const Color(0xFF004d00), const Color(0xFF006400),
                      _bgController.value)!,
                  Color.lerp(const Color(0xFF006400), const Color(0xFF1a5200),
                      _bgController.value)!,
                  Color.lerp(const Color(0xFF1a5200), const Color(0xFF004d00),
                      _bgController.value)!,
                ],
              ),
            ),
            child: child,
          );
        },
        child: Stack(
          children: [
            _FloatingTokens(controller: _floatController),
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _logoController,
                    builder: (context, child) => Transform.scale(
                      scale: _logoScale.value,
                      child: child,
                    ),
                    child: AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) => Transform.rotate(
                        angle: _logoRotate.value,
                        child: child,
                      ),
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5)
                          ],
                        ),
                        child: const Center(
                          child: Text('🎲',
                              style: TextStyle(fontSize: 70)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('Ludo Dzayri',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(color: Colors.black26, blurRadius: 10)
                          ])),
                  const SizedBox(height: 8),
                  Text('Play. Capture. Win!',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                          letterSpacing: 1)),
                  const SizedBox(height: 60),
                  _buildPlayButton(context),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _iconBtn(Icons.settings, 'Settings', () {}),
                      const SizedBox(width: 24),
                      _iconBtn(Icons.volume_up, 'Sound', () {}),
                      const SizedBox(width: 24),
                      _iconBtn(Icons.leaderboard, 'Scores', () {}),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const ModeSelectScreen())),
      child: Container(
        width: 220,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: Colors.orange.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 3)
          ],
        ),
        child: const Center(
          child: Text('PLAY NOW',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3)),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white30),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.7), fontSize: 11)),
        ],
      ),
    );
  }
}

class _FloatingTokens extends StatelessWidget {
  final AnimationController controller;
  const _FloatingTokens({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _TokensPainter(controller.value),
        );
      },
    );
  }
}

class _TokensPainter extends CustomPainter {
  final double t;
  _TokensPainter(this.t);

  static final _rng = Random(42);
  static final _tokens = List.generate(10, (i) => [
        _rng.nextDouble(),
        _rng.nextDouble(),
        _rng.nextDouble() * 20 + 10,
        [0xFFE53935, 0xFF43A047, 0xFFFDD835, 0xFF1E88E5][i % 4],
      ]);

  @override
  void paint(Canvas canvas, Size size) {
    for (final tk in _tokens) {
      final x = (tk[0] as double) * size.width;
      final y = ((tk[1] as double) + t * 0.05) % 1.0 * size.height;
      final r = (tk[2] as double);
      final color = Color(tk[3] as int).withOpacity(0.2);
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_TokensPainter old) => old.t != t;
}
