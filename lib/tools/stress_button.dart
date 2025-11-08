import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class StressButton extends StatefulWidget {
  const StressButton({super.key});

  @override
  State<StressButton> createState() => _StressButtonState();
}

class _StressButtonState extends State<StressButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _breathAnimation;
  late Animation<double> _pulseAnimation;
  final Random _random = Random();
  
  static const List<String> _calmMessages = [
    'Breathe in... and out...',
    'Let go of tension...',
    'You\'re doing great!',
    'This moment is yours...',
    'Find your center...',
    'Peace begins with a breath...',
    'You are enough...',
  ];
  
  static const List<Color> _calmColors = [
    Colors.blue,
    Colors.teal,
    Colors.indigo,
    Colors.purple,
    Colors.deepPurple,
  ];
  
  String _currentMessage = 'Feeling stressed?';
  bool _isCalming = false;
  int _breathCount = 0;
  Color _currentColor = Colors.blue;
  
  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8), // Full breath cycle
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _breathCount++;
          if (_breathCount >= 3) {
            _endCalming();
          } else {
            _updateMessage();
            _animationController.repeat(reverse: true);
          }
        }
      });
    
    _breathAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _animationController.reverse();
          } else if (status == AnimationStatus.dismissed) {
            _animationController.forward();
          }
        }),
    );
  }
  
  void _updateMessage() {
    setState(() {
      _currentMessage = _calmMessages[_random.nextInt(_calmMessages.length)];
      _currentColor = _calmColors[_random.nextInt(_calmColors.length)];
    });
  }
  
  void _startCalming() {
    if (_isCalming) return;
    
    setState(() {
      _isCalming = true;
      _breathCount = 0;
      _updateMessage();
    });
    
    _animationController.forward();
  }
  
  void _endCalming() {
    _animationController.stop();
    setState(() {
      _isCalming = false;
      _currentMessage = 'Feeling better now? 😌';
    });
    
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentMessage = 'Feeling stressed?';
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            'Stress Relief',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Breathing circle
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final size = _isCalming 
                  ? 150.0 * (0.7 + _breathAnimation.value * 0.6)
                  : 150.0;
                  
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      _isCalming 
                          ? _currentColor.withOpacity(0.7)
                          : theme.colorScheme.primary.withOpacity(0.7),
                      _isCalming 
                          ? _currentColor.withOpacity(0.2)
                          : theme.colorScheme.primary.withOpacity(0.2),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isCalming ? _currentColor : theme.colorScheme.primary)
                          .withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _isCalming
                        ? Text(
                            _breathAnimation.value < 0.5 ? 'Breathe In' : 'Breathe Out',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Icon(
                            Icons.self_improvement,
                            size: 60,
                            color: Colors.white,
                          ),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // Message
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _currentMessage,
              key: ValueKey<String>(_currentMessage),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Action button
          if (!_isCalming)
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: ElevatedButton(
                    onPressed: _startCalming,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 4,
                    ),
                    child: const Text(
                      'Start Relaxing',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            )
          else
            OutlinedButton(
              onPressed: _endCalming,
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.primary,
                side: BorderSide(color: theme.colorScheme.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('I\'m feeling better'),
            ),
          
          if (_isCalming) ...[
            const SizedBox(height: 16),
            Text(
              'Breath ${_breathCount + 1} of 3',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
