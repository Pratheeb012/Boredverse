import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RandomDice extends StatefulWidget {
  const RandomDice({Key? key}) : super(key: key);

  @override
  State<RandomDice> createState() => _RandomDiceState();
}

class _RandomDiceState extends State<RandomDice> with SingleTickerProviderStateMixin {
  int leftDie = 1;
  int rightDie = 1;
  int total = 2;
  bool isRolling = false;
  late AnimationController _controller;
  late Animation<double> _animation;
  late AudioPlayer _audioPlayer;
  final Random _random = Random();
  
  // Dice rotation states
  double leftXRotation = 0.0;
  double leftYRotation = 0.0;
  double rightXRotation = 0.0;
  double rightYRotation = 0.0;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _playDiceSound();
          setState(() => isRolling = false);
        }
      });
  }
  
  Future<void> _playDiceSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/dice_roll.mp3'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> rollDice() async {
    if (isRolling) return;
    
    setState(() {
      isRolling = true;
      // Generate random rotations for 3D effect
      leftXRotation = _random.nextDouble() * 2 * pi;
      leftYRotation = _random.nextDouble() * 2 * pi;
      rightXRotation = _random.nextDouble() * 2 * pi;
      rightYRotation = _random.nextDouble() * 2 * pi;
    });
    
    // Reset and start animation
    _controller.reset();
    await _controller.forward();
    
    // Generate new numbers
    setState(() {
      leftDie = _random.nextInt(6) + 1;
      rightDie = _random.nextInt(6) + 1;
      total = leftDie + rightDie;
    });
  }

  // Build a 3D dice with the given value and rotation
  Widget _build3DDice(int value, double xRotation, double yRotation, double size) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(xRotation * _animation.value)
            ..rotateY(yRotation * _animation.value),
          alignment: FractionalOffset.center,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _buildDiceFace(value, size),
          ),
        );
      },
    );
  }

  // Build the face of the dice with dots
  Widget _buildDiceFace(int value, double size) {
    const dotColor = Colors.black87;
    final dotSize = size * 0.15;
    
    switch (value) {
      case 1:
        return Center(
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: const BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        );
      case 2:
        return Stack(
          children: [
            Positioned(
              top: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
          ],
        );
      case 3:
        return Stack(
          children: [
            Positioned(
              top: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.5 - dotSize / 2,
              left: size * 0.5 - dotSize / 2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
          ],
        );
      case 4:
        return Stack(
          children: [
            Positioned(
              top: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
          ],
        );
      case 5:
        return Stack(
          children: [
            Positioned(
              top: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.5 - dotSize / 2,
              left: size * 0.5 - dotSize / 2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
          ],
        );
      case 6:
        return Stack(
          children: [
            Positioned(
              top: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.5 - dotSize / 2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              top: size * 0.5 - dotSize / 2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              left: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
            Positioned(
              bottom: size * 0.2,
              right: size * 0.2,
              child: _buildDot(dotSize, dotColor),
            ),
          ],
        );
      default:
        return Container();
    }
  }

  // Helper widget to build a single dot
  Widget _buildDot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final diceSize = size.shortestSide * 0.3;
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: GestureDetector(
        onTap: rollDice,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              Text(
                'Dice Roller',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 40),
              
              // 3D Dice
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _build3DDice(leftDie, leftXRotation, leftYRotation, diceSize),
                  _build3DDice(rightDie, rightXRotation, rightYRotation, diceSize),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // Total
              Text(
                'Total: $total',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onBackground,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Roll Button
              AnimatedScale(
                scale: isRolling ? 0.95 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: ElevatedButton(
                  onPressed: isRolling ? null : rollDice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: isRolling ? 2 : 8,
                  ),
                  child: Text(
                    isRolling ? 'Rolling...' : 'ROLL',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              


              
              // Instructions
              Text(
                'Tap anywhere to roll',
                style: TextStyle(
                  // Using withOpacity() for simplicity; precision loss is acceptable for UI theming
                  color: theme.colorScheme.onBackground.withOpacity(0.6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}