import 'dart:math';
import 'package:flutter/material.dart';

class RandomNumber extends StatefulWidget {
  const RandomNumber({super.key});

  @override
  State<RandomNumber> createState() => _RandomNumberState();
}

class _RandomNumberState extends State<RandomNumber> with SingleTickerProviderStateMixin {
  int number = 0;
  late AnimationController _glowController;
  final Random _random = Random();
  final List<Color> _neonColors = [
    const Color(0xFF00F0FF),
    const Color(0xFFFF00FF),
    const Color(0xFFFF3E9D),
    const Color(0xFF00FFA3),
    const Color(0xFFFFD300),
  ];
  Color _currentColor = const Color(0xFF00F0FF);

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _currentColor = _neonColors[_random.nextInt(_neonColors.length)];
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void generate() {
    setState(() {
      number = _random.nextInt(999999);
      _currentColor = _neonColors[_random.nextInt(_neonColors.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Glowing number display
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _currentColor.withOpacity(0.1),
                      _currentColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _currentColor.withOpacity(0.3),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _currentColor.withOpacity(0.5 * _glowController.value),
                      blurRadius: 20 * _glowController.value,
                      spreadRadius: 2 * _glowController.value,
                    ),
                  ],
                ),
                child: Text(
                  number.toString().padLeft(6, '0'),
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: _currentColor,
                    fontFamily: 'Digital', // Consider adding a digital font in pubspec.yaml
                    shadows: [
                      Shadow(
                        color: _currentColor.withOpacity(0.8),
                        blurRadius: 10,
                      ),
                      Shadow(
                        color: _currentColor.withOpacity(0.6),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          // Subtitle text
          const Text(
            'No logic, no limits.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          // Generate button with glow effect
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return ElevatedButton(
                onPressed: generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _currentColor.withOpacity(0.1),
                  foregroundColor: _currentColor,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(
                      color: _currentColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  elevation: 0,
                  shadowColor: _currentColor.withOpacity(0.3),
                ),
                child: Text(
                  'GENERATE',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: _currentColor,
                    shadows: [
                      BoxShadow(
                        color: _currentColor.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
