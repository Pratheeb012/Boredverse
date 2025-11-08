import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:confetti/confetti.dart';

class SpinnerFate extends StatefulWidget {
  const SpinnerFate({super.key});

  @override
  State<SpinnerFate> createState() => _SpinnerFateState();
}

class _SpinnerFateState extends State<SpinnerFate> with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _options = [
    {'text': 'Yes!', 'color': Colors.green, 'icon': Icons.check_circle_outline},
    {'text': 'No', 'color': Colors.red, 'icon': Icons.cancel_outlined},
    {'text': 'Eat', 'color': Colors.orange, 'icon': Icons.restaurant},
    {'text': 'Sleep', 'color': Colors.blue, 'icon': Icons.hotel},
    {'text': 'Maybe', 'color': Colors.purple, 'icon': Icons.help_outline},
    {'text': 'Try Again', 'color': Colors.teal, 'icon': Icons.refresh},
    {'text': 'No Way', 'color': Colors.redAccent, 'icon': Icons.thumb_down},
    {'text': '50/50', 'color': Colors.amber, 'icon': Icons.change_circle_outlined},
  ];

  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  double _spinValue = 0.0;
  bool _isSpinning = false;
  int _selectedIndex = 0;
  final Random _random = Random();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final double _spinnerSize = 250.0;
  late ConfettiController _confettiController;
  final _confettiColors = [
    Colors.green,
    Colors.blue,
    Colors.pink,
    Colors.orange,
    Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..addListener(() {
        setState(() {
          _spinValue = _spinAnimation.value;
        });
      });
  }

  @override
  void dispose() {
    _spinController.dispose();
    _audioPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _playSpinSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/wheel_spin.mp3'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  void _spin() {
    if (_isSpinning) return;
    
    setState(() {
      _isSpinning = true;
      _selectedIndex = _random.nextInt(_options.length);
    });

    // Play spin sound
    _playSpinSound();

    // Calculate random spin (at least 5 full rotations + offset to selected index)
    final fullRotations = 5 + _random.nextInt(3);
    final targetRotation = fullRotations * 2 * pi + (2 * pi * _selectedIndex / _options.length);
    
    _spinAnimation = Tween<double>(
      begin: _spinValue,
      end: _spinValue + targetRotation,
    ).animate(
      CurvedAnimation(
        parent: _spinController,
        curve: Curves.easeOutCubic,
      ),
    );

    _spinController.forward(from: 0).then((_) async {
      setState(() {
        _isSpinning = false;
      });
      
      // Trigger confetti and vibration
      _confettiController.play();
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 500);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedOption = _options[_selectedIndex];
    
    return Stack(
      children: [
        // Confetti
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: _confettiColors,
            createParticlePath: (size) {
              final path = Path();
              path.addOval(Rect.fromCircle(center: Offset.zero, radius: 4));
              return path;
            },
            numberOfParticles: 20,
            maxBlastForce: 30,
            minBlastForce: 10,
            emissionFrequency: 0.1,
          ),
        ),
        
        // Main content
        Center(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Spinner
          Stack(
            alignment: Alignment.center,
            children: [
              // Spinner wheel
              Transform.rotate(
                angle: _spinValue,
                child: Container(
                  width: _spinnerSize,
                  height: _spinnerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.5),
                      width: 8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _SpinnerPainter(
                      options: _options,
                      rotation: _spinValue,
                    ),
                  ),
                ),
              ),
              
              // Center circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surface,
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.refresh,
                    color: theme.colorScheme.primary,
                    size: 32,
                  ),
                  onPressed: _isSpinning ? null : _spin,
                ),
              ),
              
              // Pointer
              Positioned(
                top: 10,
                child: Icon(
                  Icons.arrow_drop_down,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 40),
          
          // Result display
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Color.lerp(
                selectedOption['color'].withOpacity(0.1),
                theme.colorScheme.surface,
                _isSpinning ? 1.0 : 0.0,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isSpinning
                    ? Colors.transparent
                    : selectedOption['color'].withOpacity(0.5),
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isSpinning ? Icons.autorenew : selectedOption['icon'],
                  color: _isSpinning
                      ? theme.colorScheme.onSurface.withOpacity(0.5)
                      : selectedOption['color'],
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  _isSpinning ? 'Spinning...' : selectedOption['text'],
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: _isSpinning
                        ? theme.colorScheme.onSurface.withOpacity(0.7)
                        : selectedOption['color'],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Spin button
          SizedBox(
            width: 200,
            height: 56,
            child: ElevatedButton(
              onPressed: _isSpinning ? null : _spin,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 3,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSpinning
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'SPIN',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
            ),
          ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  final List<Map<String, dynamic>> options;
  final double rotation;
  
  _SpinnerPainter({
    required this.options,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweepAngle = 2 * pi / options.length;
    
    // Draw segments
    for (int i = 0; i < options.length; i++) {
      final startAngle = i * sweepAngle + rotation;
      final paint = Paint()
        ..color = options[i]['color'].withOpacity(0.7)
        ..style = PaintingStyle.fill;
      
      // Draw segment
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          sweepAngle,
          false,
        )
        ..close();
      
      canvas.drawPath(path, paint);
      
      // Draw segment border
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      
      canvas.drawPath(path, borderPaint);
      
      // Draw text
      final textPainter = TextPainter(
        text: TextSpan(
          text: options[i]['text'],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black54,
                blurRadius: 2,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();
      
      final textAngle = startAngle + sweepAngle / 2;
      final textX = center.dx + (radius * 0.6) * cos(textAngle) - textPainter.width / 2;
      final textY = center.dy + (radius * 0.6) * sin(textAngle) - textPainter.height / 2;
      
      canvas.save();
      canvas.translate(textX + textPainter.width / 2, textY + textPainter.height / 2);
      canvas.rotate(textAngle + pi / 2);
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
    
    // Draw center circle
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 15, centerPaint);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => true;
}
