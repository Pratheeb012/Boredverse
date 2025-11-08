import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:vibration/vibration.dart';

class MysteryBox extends StatefulWidget {
  const MysteryBox({super.key});

  @override
  State<MysteryBox> createState() => _MysteryBoxState();
}

class _MysteryBoxState extends State<MysteryBox> with SingleTickerProviderStateMixin {
  final List<String> _messages = [
    'Congrats! Nothing happened.',
    'Wow. Much surprise. Very mystery.',
    'The real treasure was the friends we made along the way. Just kidding, it\'s nothing.',
    'You won... my disappointment.',
    'Error 404: Mystery not found.',
    'The mystery remains unsolved.',
    'You\'ve found... air!',
    'This is why we can\'t have nice things.',
    'The anticipation was better anyway.',
    'Ta-da! ...Wait, that\'s it?',
  ];

  late final AnimationController _animationController;
  late final Animation<double> _lidAnimation;
  late final Animation<double> _glowAnimation;
  final Random _random = Random();
  bool _isOpen = false;
  String? _currentMessage;
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _lidAnimation = Tween<double>(begin: 0, end: -0.5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _animationController.reverse();
          } else if (status == AnimationStatus.dismissed && _isOpen) {
            _animationController.forward();
          }
        }),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _openBox() async {
    if (_isOpen) return;
    
    setState(() {
      _isOpen = true;
      _currentMessage = _messages[_random.nextInt(_messages.length)];
    });

    _animationController.forward();
    _confettiController.play();
    
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(duration: 100);
    }
  }

  void _resetBox() {
    setState(() {
      _isOpen = false;
      _currentMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final boxSize = min(
      min(size.width, size.height) * 0.6,  // Max 60% of smallest dimension
      300.0,  // But no more than 300 logical pixels
    );
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Confetti
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      colors: const [
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                        Colors.yellow,
                        Colors.purple,
                        Colors.orange,
                      ],
                      createParticlePath: (size) {
                        final path = Path();
                        path.addOval(Rect.fromCircle(center: Offset.zero, radius: 4));
                        return path;
                      },
                      numberOfParticles: 30,
                      maxBlastForce: 30,
                      minBlastForce: 15,
                    ),
                  ),
                  
                  // Main content
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Gift Box
                      GestureDetector(
                        onTap: _openBox,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Glow effect
                            AnimatedBuilder(
                              animation: _glowAnimation,
                              builder: (context, child) {
                                return Container(
                                  width: boxSize * 1.5,
                                  height: boxSize * 1.5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.yellow.withOpacity(0.2 * _glowAnimation.value),
                                        blurRadius: 30 * _glowAnimation.value,
                                        spreadRadius: 10 * _glowAnimation.value,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            
                            // Gift box
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Lid
                                AnimatedBuilder(
                                  animation: _lidAnimation,
                                  builder: (context, _) {
                                    return Transform.translate(
                                      offset: Offset(0, _lidAnimation.value * boxSize * 0.5),
                                      child: Transform.rotate(
                                        angle: _isOpen ? -0.2 : 0,
                                        child: Container(
                                          width: boxSize,
                                          height: boxSize * 0.2,
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(8),
                                              topRight: Radius.circular(8),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.3),
                                                blurRadius: 10,
                                                spreadRadius: 2,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: boxSize * 0.8,
                                              height: boxSize * 0.1,
                                              decoration: BoxDecoration(
                                                color: Colors.green,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                
                                // Box body
                                Container(
                                  width: boxSize,
                                  height: boxSize * 0.5,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: _isOpen
                                        ? Text(
                                            '?',
                                            style: TextStyle(
                                              fontSize: boxSize * 0.3,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : Text(
                                            'TAP ME',
                                            style: TextStyle(
                                              fontSize: boxSize * 0.1,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Message display
                      if (_currentMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Text(
                            _currentMessage!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _resetBox,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try Again'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ] else
                        const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
              ),
            ),
          ),
        );
      },
    );
  }
}