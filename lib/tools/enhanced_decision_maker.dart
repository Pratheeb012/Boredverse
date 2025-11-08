import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EnhancedDecisionMaker extends StatefulWidget {
  const EnhancedDecisionMaker({super.key});

  @override
  State<EnhancedDecisionMaker> createState() => _EnhancedDecisionMakerState();
}

class _EnhancedDecisionMakerState extends State<EnhancedDecisionMaker> with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  
  String result = '';
  bool _isDeciding = false;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  final List<String> _lazyOptions = [
    'Take a nap',
    'Sleep on it',
    'Do it later',
    'Watch some cat videos first',
    'Ask someone else to decide',
    'Flip a coin',
    'Eat something first',
    'Scroll social media'
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _controllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_controllers.length > 2) {
      setState(() {
        _controllers[index].dispose();
        _controllers.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need at least 2 options!')),
      );
    }
  }

  void _decide() async {
    if (_controllers.every((controller) => controller.text.trim().isEmpty)) {
      setState(() {
        result = 'How about you give me something to work with? 🧐';
      });
      return;
    }

    setState(() {
      _isDeciding = true;
      result = '';
    });

    // Add dramatic pause
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Haptic feedback
    HapticFeedback.mediumImpact();
    
    // Shake animation
    await _shakeController.forward(from: 0);

    setState(() {
      _isDeciding = false;
      
      // 30% chance to pick a lazy option
      final random = Random();
      if (random.nextDouble() < 0.3) {
        result = _lazyOptions[random.nextInt(_lazyOptions.length)];
      } else {
        // Filter out empty options
        final nonEmptyOptions = _controllers
            .where((controller) => controller.text.trim().isNotEmpty)
            .map((c) => c.text.trim())
            .toList();
            
        if (nonEmptyOptions.isEmpty) {
          result = 'Just take a nap instead. 😴';
        } else {
          // Slightly bias towards the first option (usually the lazy one)
          final bias = random.nextDouble() < 0.6 ? 0 : 1;
          result = nonEmptyOptions[bias % nonEmptyOptions.length];
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text(
          'Decision Maker',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 20),
        
        // Options List
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: Column(
            children: List.generate(_controllers.length, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controllers[index],
                      decoration: InputDecoration(
                        labelText: 'Option ${String.fromCharCode(65 + index)}',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: _controllers.length > 2
                            ? IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                                onPressed: () => _removeOption(index),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ),
        ),
        
        // Add Option Button
        TextButton.icon(
          onPressed: _addOption,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Add another option'),
        ),
        
        const SizedBox(height: 20),
        
        // Decide Button
        AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) {
            final value = _shakeAnimation.value;
            return Transform.translate(
              offset: Offset(
                sin(value * 10 * pi) * 10 * (1 - value),
                0,
              ),
              child: child,
            );
          },
          child: ElevatedButton(
            onPressed: _isDeciding ? null : _decide,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              elevation: 5,
              shadowColor: theme.colorScheme.primary.withOpacity(0.3),
            ),
            child: _isDeciding
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : const Text(
                    'DECIDE FOR ME',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Result
        if (result.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.secondaryContainer,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'You should definitely choose:',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
