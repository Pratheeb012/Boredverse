import 'dart:math';
import 'package:flutter/material.dart';

class FoodSuggestor extends StatefulWidget {
  const FoodSuggestor({super.key});

  @override
  State<FoodSuggestor> createState() => _FoodSuggestorState();
}

class _FoodSuggestorState extends State<FoodSuggestor> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;
  final Random _random = Random();
  
  final Map<String, Map<String, dynamic>> _foodCategories = {
    'Italian': {
      'icon': Icons.local_pizza,
      'color': Colors.red[300]!,
      'items': [
        {'name': 'Pizza 🍕', 'emoji': '🍕'},
        {'name': 'Pasta 🍝', 'emoji': '🍝'},
        {'name': 'Risotto 🍚', 'emoji': '🍚'},
        {'name': 'Lasagna 🧆', 'emoji': '🧆'},
        {'name': 'Tiramisu 🍰', 'emoji': '🍰'},
      ],
    },
    'Asian': {
      'icon': Icons.ramen_dining,
      'color': Colors.orange[300]!,
      'items': [
        {'name': 'Sushi 🍣', 'emoji': '🍣'},
        {'name': 'Ramen 🍜', 'emoji': '🍜'},
        {'name': 'Dumplings 🥟', 'emoji': '🥟'},
        {'name': 'Pad Thai 🍲', 'emoji': '🍲'},
        {'name': 'Spring Rolls 🌯', 'emoji': '🌯'},
      ],
    },
    'Indian': {
      'icon': Icons.emoji_food_beverage,
      'color': Colors.yellow[700]!,
      'items': [
        {'name': 'Butter Chicken 🍗', 'emoji': '🍗'},
        {'name': 'Biryani 🍛', 'emoji': '🍛'},
        {'name': 'Samosas 🥟', 'emoji': '🥟'},
        {'name': 'Tikka Masala 🍖', 'emoji': '🍖'},
        {'name': 'Gulab Jamun 🍡', 'emoji': '🍡'},
      ],
    },
    'Mexican': {
      'icon': Icons.local_dining,
      'color': Colors.green[400]!,
      'items': [
        {'name': 'Tacos 🌮', 'emoji': '🌮'},
        {'name': 'Burritos 🌯', 'emoji': '🌯'},
        {'name': 'Nachos 🌮', 'emoji': '🌮'},
        {'name': 'Quesadilla 🧀', 'emoji': '🧀'},
        {'name': 'Churros 🍩', 'emoji': '🍩'},
      ],
    },
    'Breakfast': {
      'icon': Icons.breakfast_dining,
      'color': Colors.blue[300]!,
      'items': [
        {'name': 'Pancakes 🥞', 'emoji': '🥞'},
        {'name': 'Waffles 🧇', 'emoji': '🧇'},
        {'name': 'Omelette 🍳', 'emoji': '🍳'},
        {'name': 'Smoothie Bowl 🥣', 'emoji': '🥣'},
        {'name': 'Avocado Toast 🥑', 'emoji': '🥑'},
      ],
    },
    'Desserts': {
      'icon': Icons.icecream,
      'color': Colors.purple[300]!,
      'items': [
        {'name': 'Ice Cream 🍦', 'emoji': '🍦'},
        {'name': 'Chocolate Cake 🍫', 'emoji': '🍫'},
        {'name': 'Cheesecake 🍰', 'emoji': '🍰'},
        {'name': 'Macarons 🍪', 'emoji': '🍪'},
        {'name': 'Mochi 🍡', 'emoji': '🍡'},
      ],
    },
  };

  late String _currentCategory;
  late Map<String, dynamic> _currentCategoryData;
  late Map<String, dynamic> _currentFood;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 5.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: -2.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Set initial category and food
    _currentCategory = _foodCategories.keys.first;
    _currentCategoryData = _foodCategories[_currentCategory]!;
    _currentFood = _currentCategoryData['items'][0];
  }

  void _suggestFood() {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    // Start animations
    _animationController.reset();
    _animationController.forward();
    
    // Simulate loading delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      
      setState(() {
        // Select a random food from current category
        final items = _currentCategoryData['items'] as List;
        _currentFood = items[_random.nextInt(items.length)];
        _isLoading = false;
      });
    });
  }
  
  void _changeCategory(String category) {
    if (_isLoading) return;
    
    setState(() {
      _currentCategory = category;
      _currentCategoryData = _foodCategories[category]!;
      // Select a random food from the new category
      final items = _currentCategoryData['items'] as List;
      _currentFood = items[_random.nextInt(items.length)];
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
    final categoryColor = _currentCategoryData['color'] as Color;
    
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: categoryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: categoryColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(0.2),
            blurRadius: 10.0,
            spreadRadius: 2.0,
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
              children: _foodCategories.entries.map((entry) {
                final isSelected = entry.key == _currentCategory;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(entry.key),
                    selected: isSelected,
                    onSelected: (_) => _changeCategory(entry.key),
                    backgroundColor: Colors.transparent,
                    selectedColor: entry.value['color'].withOpacity(0.3),
                    checkmarkColor: entry.value['color'],
                    labelStyle: TextStyle(
                      color: isSelected ? entry.value['color'] : theme.textTheme.bodyLarge?.color,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    avatar: Icon(
                      entry.value['icon'],
                      color: isSelected ? entry.value['color'] : theme.iconTheme.color?.withOpacity(0.7),
                      size: 20.0,
                    ),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: isSelected ? entry.value['color'] : Colors.grey.shade400,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: 24.0),
          
          // Food display
          AnimatedBuilder(
            animation: _bounceAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _bounceAnimation.value),
                child: child,
              );
            },
            child: AnimatedScale(
              scale: _isLoading ? 0.9 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Column(
                children: [
                  Text(
                    _currentFood['emoji'],
                    style: const TextStyle(fontSize: 80.0),
                  ),
                  const SizedBox(height: 8.0),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: Text(
                      _isLoading ? '...' : _currentFood['name'],
                      key: ValueKey<String>('${_currentFood['name']}-${_isLoading}'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Text(
                    _currentCategory,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: categoryColor,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24.0),
          
          // Suggest button
          ElevatedButton(
            onPressed: _suggestFood,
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
            child: _isLoading
                ? const SizedBox(
                    width: 20.0,
                    height: 20.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Suggest Food',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
          ),
          
          const SizedBox(height: 8.0),
          
          // Hint text
          Text(
            'Tap the button to get a random suggestion!',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
