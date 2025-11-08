import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

class MoodFrog extends StatefulWidget {
  const MoodFrog({super.key});

  @override
  State<MoodFrog> createState() => _MoodFrogState();
}

class _MoodFrogState extends State<MoodFrog> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _bounceAnimation;
  final Random _random = Random();
  
  final List<FrogMood> _moods = [
    FrogMood(
      'Chill',
      Icons.sentiment_very_satisfied,
      Colors.lightGreen,
      'Your vibe: Zen Master',
      ['Relaxed', 'At peace', 'In the zone', 'Feeling groovy'],
    ),
    FrogMood(
      'Hungry',
      Icons.fastfood,
      Colors.orange,
      'Your vibe: Snack Seeker',
      ['Feed me!', 'Belly rumbling', 'Where are the flies?', 'Snack time!'],
    ),
    FrogMood(
      'Sleepy',
      Icons.nightlight_round,
      Colors.indigo,
      'Your vibe: Nap Enthusiast',
      ['Zzz...', 'Just 5 more minutes', 'Too early', 'Nap time!'],
    ),
    FrogMood(
      'Confused',
      Icons.help_outline,
      Colors.deepPurple,
      'Your vibe: Puzzled Amphibian',
      ['Wait, what?', 'Huh?', 'I was sure...', 'That makes no sense'],
    ),
    FrogMood(
      'Excited',
      Icons.celebration,
      Colors.pink,
      'Your vibe: Party Animal',
      ['Woo!', 'This is amazing!', 'Best day ever!', 'Ribbit!'],
    ),
    FrogMood(
      'Grumpy',
      Icons.mood_bad,
      Colors.deepOrange,
      'Your vibe: Grumpy Toad',
      ['Go away', 'Not now', 'Ugh', 'Leave me alone'],
    ),
  ];

  late FrogMood _currentMood;
  String _currentMessage = 'Tap the frog to reveal your vibe';
  bool _isAnimating = false;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentMood = _moods[0];
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.4).chain(CurveTween(curve: Curves.easeInOut)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _changeMood() {
    if (_isAnimating) return;
    
    setState(() {
      _isAnimating = true;
      // Select a new random mood that's different from the current one
      FrogMood newMood;
      do {
        newMood = _moods[_random.nextInt(_moods.length)];
      } while (newMood == _currentMood && _moods.length > 1);
      
      _currentMood = newMood;
      _currentMessage = _currentMood.getRandomMessage();
    });
    
    // Animate
    _animationController.reset();
    _animationController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mood title
          Text(
            _currentMood.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: _currentMood.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Mood message
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _currentMessage,
              key: ValueKey<String>(_currentMessage),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Animated frog
          GestureDetector(
            onTapDown: (_) => setState(() => _scale = 0.95),
            onTapUp: (_) => setState(() {
              _scale = 1.0;
              _changeMood();
            }),
            onTapCancel: () => setState(() => _scale = 1.0),
            child: AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isAnimating ? 
                    (0.9 + _bounceAnimation.value * 0.3) : // Scale between 0.9 and 1.2
                    _scale,
                  child: _FrogAvatar(
                    icon: _currentMood.icon,
                    color: _currentMood.color,
                    isAnimating: _isAnimating,
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Mood description
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: _currentMood.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _currentMood.color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              _currentMood.vibe,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: _currentMood.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FrogMood {
  final String name;
  final IconData icon;
  final Color color;
  final String vibe;
  final List<String> messages;

  FrogMood(this.name, this.icon, this.color, this.vibe, this.messages);
  
  String get title => '$name Frog';
  
  String getRandomMessage() {
    final random = Random();
    return messages[random.nextInt(messages.length)];
  }
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrogMood &&
          runtimeType == other.runtimeType &&
          name == other.name;
          
  @override
  int get hashCode => name.hashCode;
}

class _FrogAvatar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isAnimating;
  
  const _FrogAvatar({
    required this.icon,
    required this.color,
    this.isAnimating = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.lightGreen[100],
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: isAnimating ? 30 : 10,
            spreadRadius: isAnimating ? 5 : 2,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Frog face
          Positioned(
            top: 20,
            child: Container(
              width: 120,
              height: 100,
              decoration: const BoxDecoration(
                color: Colors.lightGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
          
          // Eyes
          Positioned(
            top: 40,
            left: 40,
            child: _FrogEye(isLeft: true, isAnimating: isAnimating),
          ),
          Positioned(
            top: 40,
            right: 40,
            child: _FrogEye(isLeft: false, isAnimating: isAnimating),
          ),
          
          // Mouth/Expression
          Positioned(
            bottom: 50,
            child: Icon(
              icon,
              size: 40,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _FrogEye extends StatefulWidget {
  final bool isLeft;
  final bool isAnimating;
  
  const _FrogEye({
    required this.isLeft,
    required this.isAnimating,
  });

  @override
  _FrogEyeState createState() => _FrogEyeState();
}

class _FrogEyeState extends State<_FrogEye> with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;
  
  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    // Random blinking
    _scheduleBlink();
  }
  
  void _scheduleBlink() {
    Future.delayed(Duration(seconds: 2 + Random().nextInt(4)), () {
      if (mounted) {
        _blink();
      }
    });
  }
  
  void _blink() {
    if (widget.isAnimating) {
      _scheduleBlink();
      return;
    }
    
    _blinkController.forward().then((_) {
      _blinkController.reverse().then((_) {
        _scheduleBlink();
      });
    });
  }
  
  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blinkController,
      builder: (context, child) {
        final eyeHeight = 20.0 * (1.0 - _blinkController.value * 0.9);
        return Container(
          width: 20,
          height: eyeHeight < 2 ? 2 : eyeHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
