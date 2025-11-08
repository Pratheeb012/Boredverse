import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class EnhancedFakeLoading extends StatefulWidget {
  const EnhancedFakeLoading({super.key});

  @override
  State<EnhancedFakeLoading> createState() => _EnhancedFakeLoadingState();
}

class _EnhancedFakeLoadingState extends State<EnhancedFakeLoading> 
    with SingleTickerProviderStateMixin {
  double _progress = 0;
  late Timer _progressTimer;
  late Timer _messageTimer;
  late Timer _colorTimer;
  late AnimationController _pulseController;
  final Random _random = Random();
  
  // List of loading messages
  final List<String> _loadingMessages = [
    'Installing your confidence...',
    'Processing life decisions...',
    'Loading your future...',
    'Calibrating expectations...',
    'Assembling happiness...',
    'Downloading patience...',
    'Initializing destiny...',
    'Buffering your potential...',
    'Reticulating splines...',
    'Herding cats...',
    'Baking cookies...',
    'Counting to infinity...',
    'Finding your purpose...',
    'Consulting the universe...',
    'Charging good vibes...',
  ];
  
  String _currentMessage = 'Initializing...';
  Color _startColor = Colors.blue;
  Color _endColor = Colors.purple;
  
  // Color options for the gradient
  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.orange,
    Colors.teal,
    Colors.indigo,
    Colors.cyan,
    Colors.deepPurple,
  ];

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    // Progress timer (0-99% loop)
    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _progress = (_progress + 0.5) % 100;
      });
    });
    
    // Message change timer
    _messageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        String newMessage;
        do {
          newMessage = _loadingMessages[_random.nextInt(_loadingMessages.length)];
        } while (newMessage == _currentMessage && _loadingMessages.length > 1);
        _currentMessage = newMessage;
      });
    });
    
    // Color transition timer
    _changeColors();
    _colorTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _changeColors();
    });
  }
  
  void _changeColors() {
    setState(() {
      _startColor = _endColor;
      do {
        _endColor = _colorOptions[_random.nextInt(_colorOptions.length)];
      } while (_endColor == _startColor && _colorOptions.length > 1);
    });
  }

  @override
  void dispose() {
    _progressTimer.cancel();
    _messageTimer.cancel();
    _colorTimer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(seconds: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _startColor.withOpacity(0.8),
              _endColor.withOpacity(0.8),
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading spinner
                FadeTransition(
                  opacity: _pulseController,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.cardColor.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: CircularProgressIndicator(
                      value: _progress / 100,
                      strokeWidth: 8,
                      backgroundColor: theme.colorScheme.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Progress percentage
                Text(
                  '${_progress.toStringAsFixed(0)}%',
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: theme.colorScheme.onBackground,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black.withOpacity(0.2),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Loading message
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SizeTransition(
                        sizeFactor: animation,
                        axis: Axis.vertical,
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    _currentMessage,
                    key: ValueKey<String>(_currentMessage),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onBackground.withOpacity(0.9),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Progress bar
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 300),
                    alignment: Alignment.centerLeft,
                    widthFactor: _progress / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.5),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Subtitle
                Text(
                  'This may take a while. Or forever. Who knows?',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onBackground.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
