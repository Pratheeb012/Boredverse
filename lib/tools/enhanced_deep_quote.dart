import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EnhancedDeepQuote extends StatefulWidget {
  const EnhancedDeepQuote({super.key});

  @override
  State<EnhancedDeepQuote> createState() => _EnhancedDeepQuoteState();
}

class _EnhancedDeepQuoteState extends State<EnhancedDeepQuote> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  final Random _random = Random();
  
  static const List<Map<String, dynamic>> _quoteCategories = [
    {
      'name': 'Wisdom',
      'color': Colors.indigo,
      'icon': Icons.auto_awesome,
      'quotes': [
        'The only true wisdom is in knowing you know nothing. - Socrates',
        'The more I learn, the more I realize how much I don\'t know. - Albert Einstein',
        'Knowing yourself is the beginning of all wisdom. - Aristotle',
        'The only way to do great work is to love what you do. - Steve Jobs',
        'The journey of a thousand miles begins with one step. - Lao Tzu',
      ],
    },
    {
      'name': 'Humorous',
      'color': Colors.teal,
      'icon': Icons.emoji_emotions,
      'quotes': [
        'The sky is only blue when it\'s not red.',
        'You can\'t run from your reflection, unless it\'s offline.',
        'Time is just a poorly coded loop.',
        'Dreams are unpaid subscriptions.',
        'Blink. Now you\'re older.',
        'I used to think I was indecisive, but now I\'m not so sure.',
        'The early bird can have the worm, because worms are gross and mornings are stupid.',
      ],
    },
    {
      'name': 'Motivational',
      'color': Colors.orange,
      'icon': Icons.bolt,
      'quotes': [
        'Believe you can and you\'re halfway there. - Theodore Roosevelt',
        'The future belongs to those who believe in the beauty of their dreams. - Eleanor Roosevelt',
        'Success is not final, failure is not fatal: It is the courage to continue that counts. - Winston Churchill',
        'The only limit to our realization of tomorrow is our doubts of today. - Franklin D. Roosevelt',
        'Your time is limited, don\'t waste it living someone else\'s life. - Steve Jobs',
      ],
    },
    {
      'name': 'Philosophical',
      'color': Colors.deepPurple,
      'icon': Icons.psychology,
      'quotes': [
        'I think, therefore I am. - René Descartes',
        'The unexamined life is not worth living. - Socrates',
        'We are what we repeatedly do. Excellence, then, is not an act, but a habit. - Aristotle',
        'Happiness depends upon ourselves. - Aristotle',
        'The only thing I know is that I know nothing. - Socrates',
      ],
    },
  ];

  late String _currentQuote;
  late Map<String, dynamic> _currentCategory;
  bool _isGenerating = false;
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Set initial category and quote
    _currentCategory = _quoteCategories[0];
    _currentQuote = 'Tap the button below for wisdom...';
    
    // Fade in effect on init
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });
  }

  void _generateQuote() {
    if (_isGenerating) return;
    
    setState(() {
      _isGenerating = true;
      _opacity = 0.0; // Fade out current quote
    });
    
    // Start animations
    _animationController.reset();
    _animationController.forward();
    
    // Simulate loading delay
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      
      setState(() {
        // Select a random quote from current category
        final quotes = _currentCategory['quotes'] as List;
        _currentQuote = quotes[_random.nextInt(quotes.length)];
        _isGenerating = false;
        _opacity = 1.0; // Fade in new quote
      });
    });
  }
  
  void _changeCategory(Map<String, dynamic> category) {
    if (_isGenerating || category == _currentCategory) return;
    
    setState(() {
      _currentCategory = category;
      // Select a random quote from the new category
      final quotes = _currentCategory['quotes'] as List;
      _currentQuote = quotes[_random.nextInt(quotes.length)];
    });
    
    _animationController.reset();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = _currentCategory['color'] as Color;
    
    return AnimatedOpacity(
      opacity: _opacity,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: const EdgeInsets.all(16.0),
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: categoryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: categoryColor.withOpacity(0.5), width: 2.0),
          boxShadow: [
            BoxShadow(
              color: categoryColor.withOpacity(0.1),
              blurRadius: 15.0,
              spreadRadius: 2.0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Category selector
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _quoteCategories.map((category) {
                  final isSelected = category == _currentCategory;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(category['name']),
                      selected: isSelected,
                      onSelected: (_) => _changeCategory(category),
                      backgroundColor: Colors.transparent,
                      selectedColor: category['color'].withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? category['color'] : theme.textTheme.bodyLarge?.color,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      avatar: Icon(
                        category['icon'],
                        color: isSelected ? category['color'] : theme.iconTheme.color?.withOpacity(0.7),
                        size: 16.0,
                      ),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          color: isSelected ? category['color'] : Colors.grey.shade400,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            const SizedBox(height: 28.0),
            
            // Quote display
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: categoryColor.withOpacity(0.3), width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: categoryColor.withOpacity(0.1),
                      blurRadius: 10.0,
                      spreadRadius: 1.0,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.format_quote_rounded,
                      color: categoryColor.withOpacity(0.6),
                      size: 40.0,
                    ),
                    const SizedBox(height: 12.0),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        _currentQuote,
                        key: ValueKey<String>(_currentQuote),
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18.0,
                          fontStyle: FontStyle.italic,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Icon(
                      Icons.format_quote_rounded,
                      color: categoryColor.withOpacity(0.6),
                      size: 40.0,
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 28.0),
            
            // Generate button
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: ElevatedButton(
                onPressed: _generateQuote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: categoryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  elevation: 5.0,
                  shadowColor: categoryColor.withOpacity(0.4),
                ),
                child: _isGenerating
                    ? const SizedBox(
                        width: 20.0,
                        height: 20.0,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lightbulb_outline, size: 20.0),
                          const SizedBox(width: 8.0),
                          Text(
                            'Enlighten Me',
                            style: GoogleFonts.quicksand(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            
            const SizedBox(height: 8.0),
            
            // Hint text
            Text(
              'Tap to discover more wisdom...',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
