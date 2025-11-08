import 'dart:math';
import 'package:flutter/material.dart';

class DayPredictor extends StatefulWidget {
  const DayPredictor({super.key});

  @override
  State<DayPredictor> createState() => _DayPredictorState();
}

class _DayPredictorState extends State<DayPredictor> with SingleTickerProviderStateMixin {
  final List<String> predictions = [
    'You will probably eat again.',
    'A nap is inevitable.',
    'You\'ll drink coffee... or at least think about it.',
    'Your phone will distract you in 3... 2...',
    'Today\'s highlight: doing laundry.',
    'You\'ll check your phone at least 10 times.',
    'A snack is in your near future.',
    'You\'ll question your life choices at least once.',
    'The weather will be... weather-y.',
    'You\'ll think about working out. Maybe.',
    'A random memory from 5 years ago will pop up.',
    'You\'ll resist the urge to buy something online.',
    'Your pet will judge you silently.',
    'You\'ll hear a song you haven\'t heard in years.',
    'The universe says: "Meh."',
  ];

  late String currentPrediction = 'Today, you will probably eat again.';
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _isPredicting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _predict() {
    if (_isPredicting) return;

    setState(() {
      _isPredicting = true;
    });

    // Add a little delay for dramatic effect
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      
      setState(() {
        // Get a new random prediction that's different from the current one
        String newPrediction;
        do {
          newPrediction = predictions[Random().nextInt(predictions.length)];
        } while (newPrediction == currentPrediction && predictions.length > 1);
        
        currentPrediction = newPrediction;
        _isPredicting = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Crystal Ball with Glow
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow
              AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.transparent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withOpacity(0.3 * _glowAnimation.value),
                          blurRadius: 50 * _glowAnimation.value,
                          spreadRadius: 10 * _glowAnimation.value,
                        ),
                      ],
                    ),
                  );
                },
              ),
              
              // Crystal Ball
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.indigo.shade900,
                      Colors.purple.shade800,
                      Colors.blue.shade900,
                    ],
                    stops: const [0.1, 0.5, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      key: ValueKey<String>(currentPrediction),
                      currentPrediction,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 10,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              // Crystal Ball highlight
              Positioned(
                top: 30,
                left: 30,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 40),
          
          // Predict Button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isPredicting
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                  )
                : ElevatedButton.icon(
                    onPressed: _predict,
                    icon: const Icon(Icons.auto_awesome, size: 20),
                    label: const Text('Predict My Day'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                      shadowColor: Colors.purple.withOpacity(0.5),
                    ),
                  ),
          ),
          
          const SizedBox(height: 16),
          
          // Hint text
          Text(
            'The crystal ball knows all... maybe',
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
