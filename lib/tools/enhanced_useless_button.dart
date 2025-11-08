import 'package:flutter/material.dart';
import 'dart:math';

class EnhancedUselessButton extends StatefulWidget {
  const EnhancedUselessButton({super.key});

  @override
  State<EnhancedUselessButton> createState() => _EnhancedUselessButtonState();
}

class _EnhancedUselessButtonState extends State<EnhancedUselessButton> 
    with SingleTickerProviderStateMixin {
  int _pressCount = 0;
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;
  final Random _random = Random();
  
  // List of sarcastic messages that appear randomly
  final List<String> _sarcasticMessages = [
    "Such productivity!",
    "You must be very proud.",
    "This is definitely not a waste of time.",
    "The button feels very pressed right now.",
    "Have you considered a hobby?",
    "This is why we can't have nice things.",
    "Achievement unlocked: Button Presser",
    "The button is now 0.01% more pressed.",
    "Your dedication is... something.",
    "The button is judging you."
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _bounceAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    setState(() {
      _pressCount++;
    });
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSpecialPress = _pressCount >= 100;
    final randomMessage = _sarcasticMessages[_random.nextInt(_sarcasticMessages.length)];
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.secondaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              Text(
                'USELESS BUTTON',
                style: theme.textTheme.titleLarge?.copyWith(
                  letterSpacing: 2,
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 40),
              
              // Press counter
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  isSpecialPress 
                      ? 'Wow. That did something.' 
                      : 'Pressed $_pressCount time${_pressCount == 1 ? '' : 's'}.',
                  key: ValueKey<int>(_pressCount),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: isSpecialPress 
                        ? theme.colorScheme.primary 
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isSpecialPress ? FontWeight.bold : FontWeight.normal,
                    fontStyle: isSpecialPress ? FontStyle.italic : FontStyle.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              // Random sarcastic message
              if (_pressCount > 0 && _pressCount % 10 == 0 && !isSpecialPress)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    randomMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              
              const Spacer(),
              
              // The Useless Button
              GestureDetector(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                child: AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _bounceAnimation.value,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primary,
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary.withOpacity(0.3),
                              blurRadius: 15,
                              spreadRadius: 5,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'PRESS ME',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const Spacer(),
              
              // Subtitle
              Padding(
                padding: const EdgeInsets.only(bottom: 32.0),
                child: Text(
                  isSpecialPress 
                      ? 'Are you happy now?' 
                      : 'This button does absolutely nothing useful.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
