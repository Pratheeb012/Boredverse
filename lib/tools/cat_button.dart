import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

class CatButton extends StatefulWidget {
  const CatButton({super.key});

  @override
  State<CatButton> createState() => _CatButtonState();
}

class _CatButtonState extends State<CatButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;
  final Random _random = Random();
  
  static const List<Map<String, dynamic>> _catExpressions = [
    {
      'text': 'Meow! 😺',
      'emoji': '😺',
      'color': Colors.blue,
      'sound': 'Meow!'
    },
    {
      'text': 'Purrrr... 🐈',
      'emoji': '😸',
      'color': Colors.green,
      'sound': 'Purr...'
    },
    {
      'text': 'Hiss! 😾',
      'emoji': '😾',
      'color': Colors.red,
      'sound': 'Hiss!'
    },
    {
      'text': 'Mroww~ 🐾',
      'emoji': '😽',
      'color': Colors.purple,
      'sound': 'Mroww~'
    },
    {
      'text': 'Mew! 😻',
      'emoji': '😻',
      'color': Colors.orange,
      'sound': 'Mew!'
    },
    {
      'text': 'Prrrrrr... 🐈‍⬛',
      'emoji': '😼',
      'color': Colors.indigo,
      'sound': 'Prrrr...'
    },
  ];

  String _currentText = 'Touch the cat! 🐱';
  String _currentEmoji = '🐱';
  Color _currentColor = Colors.blueGrey;
  List<Widget> _pawPrints = [];
  bool _isPetted = false;
  bool _isNapping = false;
  int _petCount = 0;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -15.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -15.0, end: 5.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: -5.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _startNappingTimer();
  }
  
  void _startNappingTimer() {
    Future.delayed(const Duration(seconds: 15), () {
      if (mounted && !_isNapping && _petCount < 5) {
        setState(() {
          _isNapping = true;
          _currentText = 'Zzz... 😴';
          _currentEmoji = '😴';
          _currentColor = Colors.blueGrey[300]!;
        });
        _wakeUpAfterDelay();
      } else if (mounted) {
        _startNappingTimer();
      }
    });
  }
  
  void _wakeUpAfterDelay() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isNapping) {
        _wakeUp();
      }
    });
  }
  
  void _wakeUp() {
    setState(() {
      _isNapping = false;
      _currentText = 'I\'m awake! 😺';
      _currentEmoji = '😺';
      _currentColor = Colors.blue[300]!;
    });
    _startNappingTimer();
  }

  void _interactWithCat() {
    if (_isNapping) {
      _wakeUp();
      return;
    }
    
    _petCount++;
    if (_petCount >= 5) {
      _isNapping = false;
    }
    
    final expression = _catExpressions[_random.nextInt(_catExpressions.length)];
    
    setState(() {
      _currentText = expression['text'];
      _currentEmoji = expression['emoji'];
      _currentColor = (expression['color'] as Color).withOpacity(0.2);
      _isPetted = true;
    });
    
    _animationController.reset();
    _animationController.forward();
    
    // Add a paw print
    if (_pawPrints.length > 8) {
      _pawPrints.removeAt(0);
    }
    
    setState(() {
      _pawPrints.add(
        Positioned(
          left: 20.0 + _random.nextDouble() * 160.0,
          top: 40.0 + _random.nextDouble() * 100.0,
          child: Opacity(
            opacity: 0.6,
            child: Text(
              '🐾',
              style: TextStyle(
                fontSize: 16.0 + _random.nextDouble() * 8.0,
              ),
            ),
          ),
        ),
      );
    });
    
    // Auto-clear paw prints after a delay
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _pawPrints.isNotEmpty) {
        setState(() {
          _pawPrints.removeAt(0);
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
    
    return GestureDetector(
      onTap: _interactWithCat,
      onLongPress: () {
        setState(() {
          _currentText = 'Purrrrrr... 😻';
          _currentEmoji = '😻';
          _currentColor = Colors.pink[100]!;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.all(16.0),
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: _currentColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: _currentColor, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: _currentColor.withOpacity(0.2),
              blurRadius: 10.0,
              spreadRadius: 2.0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Paw prints in the background
                ..._pawPrints,
                
                // Cat face and animations
                AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _bounceAnimation.value),
                      child: child,
                    );
                  },
                  child: AnimatedScale(
                    scale: _isPetted ? 1.1 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _currentEmoji,
                      style: const TextStyle(fontSize: 80.0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _currentText,
                key: ValueKey<String>(_currentText),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              _isNapping 
                ? 'Tap to wake me up! ⏰' 
                : 'Tap to interact! 👆',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
            if (_petCount >= 5) ...[
              const SizedBox(height: 12.0),
              Text(
                '🐾 You\'ve petted me $_petCount times! 🐾',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
