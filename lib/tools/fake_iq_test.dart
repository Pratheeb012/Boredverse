import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class FakeIQTest extends StatefulWidget {
  const FakeIQTest({super.key});

  @override
  State<FakeIQTest> createState() => _FakeIQTestState();
}

class _FakeIQTestState extends State<FakeIQTest> with SingleTickerProviderStateMixin {
  final Random _random = Random();
  int? _iqScore;
  bool _isLoading = false;
  int _currentQuestion = 0;
  int? _selectedAnswer;
  late AnimationController _loadingController;
  late Animation<double> _loadingAnimation;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What color is the sky?',
      'answers': ['Blue', 'Green', '42', 'The sky is an illusion'],
      'correct': 0,
    },
    {
      'question': 'If a tree falls in the forest...',
      'answers': [
        'It makes a sound',
        'It depends who hears it',
        'Only if you believe in trees',
        'What forest?'
      ],
      'correct': 2,
    },
    {
      'question': 'How many sides does a circle have?',
      'answers': ['0', '1', '∞', 'Yes'],
      'correct': 3,
    },
  ];

  final List<String> _iqTitles = [
    'Galactic Overmind',
    'Certified Genius',
    'Above Average Human',
    'Average Human',
    'Professional Couch Potato',
    'Sentient Rock',
  ];

  final List<String> _funnyRemarks = [
    'Your brain is so big, it has its own gravitational pull!',
    'You must be from the future with those smarts!',
    'Did you just invent a new number?',
    'Your intelligence is... statistically significant!',
    'You should probably be running the country.',
    'Are you sure you\'re not a supercomputer?',
  ];

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _loadingController.repeat();
        }
      });
    _loadingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _loadingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  String _getIqTitle(int score) {
    if (score >= 160) return _iqTitles[0];
    if (score >= 130) return _iqTitles[1];
    if (score >= 110) return _iqTitles[2];
    if (score >= 90) return _iqTitles[3];
    if (score >= 70) return _iqTitles[4];
    return _iqTitles[5];
  }

  void _answerQuestion(int answerIndex) {
    setState(() {
      _selectedAnswer = answerIndex;
    });

    // Move to next question or show result
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
        });
      } else {
        _calculateResult();
      }
    });
  }

  void _calculateResult() async {
    setState(() {
      _isLoading = true;
      _loadingController.forward();
    });

    // Simulate calculation time
    await Future.delayed(Duration(seconds: 2 + _random.nextInt(3)));

    setState(() {
      _iqScore = 60 + _random.nextInt(140); // Score between 60-200
      _isLoading = false;
      _loadingController.reset();
    });
  }

  void _restartTest() {
    setState(() {
      _iqScore = null;
      _currentQuestion = 0;
      _selectedAnswer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_iqScore == null) ...[
            // Question UI
            Text(
              'Question ${_currentQuestion + 1}/${_questions.length}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _questions[_currentQuestion]['question'],
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ...List.generate(
              _questions[_currentQuestion]['answers'].length,
              (index) => _buildAnswerOption(
                _questions[_currentQuestion]['answers'][index],
                index,
                theme,
              ),
            ),
          ] else ...[
            // Results UI
            Icon(
              _iqScore! > 130 ? Icons.psychology : Icons.psychology_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your IQ Score',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '$_iqScore',
              style: theme.textTheme.displayLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getIqTitle(_iqScore!),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _funnyRemarks[_random.nextInt(_funnyRemarks.length)],
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _restartTest,
              child: const Text('Test Again'),
            ),
          ],
          
          // Loading indicator
          if (_isLoading) ...[
            const SizedBox(height: 24),
            Column(
              children: [
                const Text('Analyzing brain waves...'),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _loadingAnimation,
                  builder: (context, child) {
                    return LinearProgressIndicator(
                      value: _loadingAnimation.value,
                      backgroundColor: theme.colorScheme.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    );
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerOption(String answer, int index, ThemeData theme) {
    final bool isSelected = _selectedAnswer == index;
    final bool isCorrect = _questions[_currentQuestion]['correct'] == index;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? (isCorrect 
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1))
              : theme.colorScheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isCorrect ? Colors.green : Colors.red)
                : theme.colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: _selectedAnswer == null ? () => _answerQuestion(index) : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? (isCorrect ? Colors.green : Colors.red)
                        : theme.colorScheme.primary.withOpacity(0.1),
                  ),
                  child: isSelected
                      ? Icon(
                          isCorrect ? Icons.check : Icons.close,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    answer,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isSelected
                          ? (isCorrect ? Colors.green : Colors.red)
                          : theme.colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
