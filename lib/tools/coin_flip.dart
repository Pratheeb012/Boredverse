import 'dart:math';
import 'package:flutter/material.dart';

class CoinFlip extends StatefulWidget {
  const CoinFlip({super.key});

  @override
  State<CoinFlip> createState() => _CoinFlipState();
}

class _CoinShinePainter extends CustomPainter {
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    // Draw shine gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      center: Alignment.center,
      colors: [
        Colors.white.withOpacity(0.8),
        Colors.white.withOpacity(0.5),
        Colors.white.withOpacity(0.0),
        Colors.white.withOpacity(0.0),
        Colors.white.withOpacity(0.3),
      ],
      stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      tileMode: TileMode.clamp,
      startAngle: 0.0,
      endAngle: 2 * pi,
    );
    
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CoinFlipState extends State<CoinFlip> with SingleTickerProviderStateMixin {
  String? result;
  bool isFlipping = false;
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  final Random _random = Random();
  int flipCount = 0;
  int headsCount = 0;
  int tailsCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // Slightly longer for better effect
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> flip() async {
    if (isFlipping) return;
    
    // Determine result first
    final isHeads = _random.nextBool();
    
    setState(() {
      isFlipping = true;
      flipCount++;
      result = isHeads ? 'Heads' : 'Tails';
      if (isHeads) {
        headsCount++;
      } else {
        tailsCount++;
      }
    });

    // Reset and start animation
    _controller.reset();
    await _controller.forward();
    
    // Update state after animation completes
    setState(() {
      result = isHeads ? 'Heads' : 'Tails';
      if (isHeads) {
        headsCount++;
      } else {
        tailsCount++;
      }
      isFlipping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isHeads = result == 'Heads';
    
    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text(
          '🪙 Coin Flip',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onBackground,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate a responsive size for the coin
            final coinSize = constraints.maxWidth > 400 
                ? 200.0 
                : constraints.maxWidth * 0.7;
                
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Coin with responsive sizing
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: coinSize,
                        maxHeight: coinSize,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: AnimatedBuilder(
                          animation: _flipAnimation,
                          builder: (context, child) {
                            final angle = _flipAnimation.value * 2 * pi;
                            final scale = 1.0 + 0.1 * sin(angle * 4); // Subtle bounce effect
                            final isBackVisible = angle > pi / 2 && angle < 3 * pi / 2;
                            
                            // Add some perspective and 3D effect
                            return Transform(
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001) // Perspective
                                ..rotateY(angle)
                                ..rotateZ(0.05 * sin(angle * 2)) // Slight wobble
                                ..scale(scale),
                              alignment: Alignment.center,
                              child: _buildCoin(isBackVisible),
                            );
                          },
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Result
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: result == null
                          ? Text(
                              'Tap to flip the coin',
                              style: TextStyle(
                                fontSize: 18,
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                            )
                          : Column(
                              children: [
                                Text(
                                  result!,
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: isHeads ? Colors.orange : Colors.blue,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${isHeads ? 'Heads' : 'Tails'}!',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'You won nothing!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Stats
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildStatRow('Total Flips', flipCount.toString()),
                          const Divider(),
                          _buildStatRow('Heads', '$headsCount (${flipCount > 0 ? (headsCount / flipCount * 100).toStringAsFixed(1) : 0}%)'),
                          const Divider(),
                          _buildStatRow('Tails', '$tailsCount (${flipCount > 0 ? (tailsCount / flipCount * 100).toStringAsFixed(1) : 0}%)'),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Flip Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: flip,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 3,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isFlipping
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'FLIP COIN',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCoinFace(String text, Color color1, Color color2, {bool isHeads = true}) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [
            color1,
            color1.withOpacity(0.8),
            color1,
            color1.withOpacity(0.7),
          ],
          stops: const [0.0, 0.3, 0.6, 1.0],
          center: Alignment.center,
          startAngle: 0,
          endAngle: 2 * pi,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Metallic shine effect
          CustomPaint(
            painter: _CoinShinePainter(),
          ),
          // Border
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 2,
              ),
            ),
          ),
          // Text
          Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: isHeads ? 36 : 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoin(bool showBack) {
    return Container(
      width: 200,
      height: 200,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Back side (Tails)
          if (showBack)
            _buildCoinFace('Tails', Colors.blue.shade700, Colors.blue.shade900, isHeads: false)
          else
            // Front side (Heads)
            _buildCoinFace('Heads', Colors.orange.shade400, Colors.orange.shade600, isHeads: true),
        ],
      ),
    );
  }
  
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
