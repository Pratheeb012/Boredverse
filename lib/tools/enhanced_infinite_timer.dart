import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EnhancedInfiniteTimer extends StatefulWidget {
  const EnhancedInfiniteTimer({super.key});

  @override
  State<EnhancedInfiniteTimer> createState() => _EnhancedInfiniteTimerState();
}

class _EnhancedInfiniteTimerState extends State<EnhancedInfiniteTimer> 
    with SingleTickerProviderStateMixin {
  int _seconds = 0;
  bool _isRunning = false;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  Timer? _timer;
  final List<String> _funnyMessages = [
    "Time waits for no one...",
    "Still counting...",
    "This is getting out of hand!",
    "Time is an illusion...",
    "Are you still watching?",
    "This is fine.",
    "The numbers, Mason! What do they mean?",
    "To infinity and beyond!",
    "This is your life now.",
    "The end is never the end is never the end...",
  ];
  String _currentMessage = '';
  
  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOutSine,
      ),
    );
    
    _updateMessage();
  }
  
  void _updateMessage() {
    setState(() {
      if (_seconds % 10 == 0 && _seconds > 0) {
        _currentMessage = _funnyMessages[(_seconds ~/ 10) % _funnyMessages.length];
      }
    });
  }
  
  void _startTimer() {
    if (_isRunning) return;
    
    setState(() {
      _isRunning = true;
      _currentMessage = "And so it begins...";
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _seconds++;
          _updateMessage();
        });
      }
    });
    
    // Haptic feedback
    HapticFeedback.mediumImpact();
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _glowController.dispose();
    super.dispose();
  }
  
  String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    
    return [
      if (hours > 0) hours.toString().padLeft(2, '0') else null,
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    ].whereType<String>().join(':');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final backgroundColor = isDark ? Colors.grey[900]! : Colors.grey[50]!;
    final textColor = isDark ? Colors.white : theme.colorScheme.primary;
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [Colors.black87, Colors.grey[900]!]
                : [Colors.blue[50]!, Colors.purple[50]!],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title with decoration
                  Container(
                    margin: const EdgeInsets.only(bottom: 32),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'INFINITE TIMER',
                      style: theme.textTheme.titleLarge?.copyWith(
                        letterSpacing: 3,
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  
                  // Timer display with glow effect
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: AnimatedBuilder(
                      animation: _glowAnimation,
                      builder: (context, child) {
                        final glowValue = _isRunning ? _glowAnimation.value : 0.0;
                        final shadowColor = primaryColor.withOpacity(0.7);
                        
                        return Text(
                          _formatTime(_seconds),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'RobotoMono',
                            letterSpacing: 4,
                            shadows: [
                              Shadow(
                                color: shadowColor.withOpacity(glowValue * 0.8),
                                blurRadius: 25 * glowValue,
                              ),
                              Shadow(
                                color: shadowColor.withOpacity(glowValue * 0.4),
                                blurRadius: 50 * glowValue,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Funny message with animated entry
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.2),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutQuart,
                          )),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      key: ValueKey<String>(_currentMessage),
                      margin: const EdgeInsets.symmetric(vertical: 24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: primaryColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _currentMessage,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.9),
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Start/Stop buttons
                  if (!_isRunning)
                    AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: _startTimer,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 5,
                          shadowColor: primaryColor.withOpacity(0.4),
                        ),
                        child: const Text(
                          'START COUNTING',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Disabled Stop button (for comedic effect)
                        AnimatedOpacity(
                          opacity: 0.5,
                          duration: const Duration(milliseconds: 500),
                          child: Transform.scale(
                            scale: 0.95,
                            child: AbsorbPointer(
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 48,
                                    vertical: 16,
                                  ),
                                  backgroundColor: Colors.grey[400],
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'STOP',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Disabled Reset button (for comedic effect)
                        AnimatedOpacity(
                          opacity: 0.7,
                          duration: const Duration(milliseconds: 500),
                          child: AbsorbPointer(
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.onSurfaceVariant,
                              ),
                              child: const Text(
                                'Reset',
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Hidden message
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.error.withOpacity(0.2),
                            ),
                          ),
                          child: Text(
                            'Just kidding! This is the INFINITE timer!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
