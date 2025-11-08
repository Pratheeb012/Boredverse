import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ComplimentGenerator extends StatefulWidget {
  const ComplimentGenerator({super.key});

  @override
  State<ComplimentGenerator> createState() => _ComplimentGeneratorState();
}

class _ComplimentGeneratorState extends State<ComplimentGenerator> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final Random _random = Random();
  
  final List<Compliment> _compliments = [
    Compliment(
      'You\'re amazing!',
      'You have the most incredible energy that lights up every room you enter.',
      Icons.favorite,
      Colors.red,
    ),
    Compliment(
      'Brilliant Mind!',
      'Your ideas are like a breath of fresh air in a world full of copycats.',
      Icons.lightbulb,
      Colors.amber,
    ),
    Compliment(
      'Code Wizard!',
      'Your code is so clean, it makes other developers emotional.',
      Icons.code,
      Colors.blue,
    ),
    Compliment(
      'Style Icon!',
      'Your fashion sense is as sharp as your wit - absolutely cutting edge!',
      Icons.style,
      Colors.purple,
    ),
    Compliment(
      'Laughter Expert',
      'Your sense of humor could power a small city - or at least make Mondays bearable!',
      Icons.emoji_emotions,
      Colors.pink,
    ),
    Compliment(
      'Productivity Pro',
      'You get more done before breakfast than most people do all week. Teach me your ways!',
      Icons.rocket_launch,
      Colors.teal,
    ),
    Compliment(
      'Creative Genius',
      'Your creativity is the human equivalent of a double rainbow. Pure magic!',
      Icons.palette,
      Colors.deepOrange,
    ),
  ];

  late Compliment _currentCompliment;
  bool _isAnimating = false;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentCompliment = _compliments[0];
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.5).chain(CurveTween(curve: Curves.easeInOut)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 1),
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

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(
      text: '${_currentCompliment.title}: ${_currentCompliment.message}',
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard!')),
      );
    }
  }

  void _generateCompliment() {
    if (_isAnimating) return;
    
    setState(() {
      _isAnimating = true;
      // Select a new random compliment that's different from the current one
      Compliment newCompliment;
      do {
        newCompliment = _compliments[_random.nextInt(_compliments.length)];
      } while (newCompliment == _currentCompliment && _compliments.length > 1);
      
      _currentCompliment = newCompliment;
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
          // Title
          Text(
            'Compliment Generator',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Compliment card
          GestureDetector(
            onTapDown: (_) => setState(() => _scale = 0.98),
            onTapUp: (_) => setState(() {
              _scale = 1.0;
              _generateCompliment();
            }),
            onTapCancel: () => setState(() => _scale = 1.0),
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                final scale = _isAnimating 
                    ? (0.9 + _scaleAnimation.value * 0.2) // Scale between 0.9 and 1.1
                    : _scale;
                    
                return Transform.scale(
                  scale: scale,
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _currentCompliment.color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _currentCompliment.icon,
                              size: 36,
                              color: _currentCompliment.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Title
                          Text(
                            _currentCompliment.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: _currentCompliment.color,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          
                          // Message
                          Text(
                            _currentCompliment.message,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.8),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          
                          // Copy button
                          IconButton(
                            icon: const Icon(Icons.copy, size: 20),
                            tooltip: 'Copy to clipboard',
                            onPressed: _copyToClipboard,
                            color: theme.colorScheme.primary.withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Generate button
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: _generateCompliment,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 3,
              ),
              child: _isAnimating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Compliment Me!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(height: 8),
          Text(
            'Tap the card or button for more',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class Compliment {
  Compliment(this.title, this.message, this.icon, this.color);
  
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Compliment &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          message == other.message;
          
  @override
  int get hashCode => title.hashCode ^ message.hashCode;
}
