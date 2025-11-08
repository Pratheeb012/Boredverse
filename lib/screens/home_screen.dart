import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../widgets/tool_button.dart';
import '../tools/random_dice.dart';
import '../tools/random_number.dart';
import '../tools/coin_flip.dart';
import '../tools/enhanced_decision_maker.dart';
import '../tools/compliment_generator.dart';
import '../tools/food_suggestor.dart';
import '../tools/mood_frog.dart';
import '../tools/fake_iq_test.dart';
import '../tools/stress_button.dart';
import '../tools/enhanced_fake_loading.dart';
import '../tools/cat_button.dart';
import '../tools/enhanced_dance_random.dart';
import '../tools/enhanced_infinite_timer.dart';
import '../tools/enhanced_fake_hacker.dart';
import '../tools/day_predictor_fixed.dart' as day_predictor;
import '../tools/death_countdown.dart';
import '../tools/spinner_fate.dart';
import '../tools/mystery_box.dart';
import '../tools/enhanced_deep_quote.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  List<Map<String, dynamic>> get tools => [
    {
      'title': 'Random Dice',
      'icon': Icons.casino,
      'widget': const RandomDice(),
    },
    {
      'title': 'Random Number',
      'icon': Icons.numbers,
      'widget': const RandomNumber(),
    },
    {
      'title': 'Coin Flip',
      'icon': Icons.monetization_on,
      'widget': const CoinFlip(),
    },
    {
      'title': 'Decision Maker',
      'icon': Icons.help_outline,
      'widget': const EnhancedDecisionMaker(),
    },
    {
      'title': 'Compliment Generator',
      'icon': Icons.favorite,
      'widget': const ComplimentGenerator(),
    },
    {
      'title': 'Food Suggestor',
      'icon': Icons.restaurant,
      'widget': const FoodSuggestor(),
    },
    {
      'title': 'Deep Quote',
      'icon': Icons.format_quote,
      'widget': const EnhancedDeepQuote(),
    },
    {
      'title': 'Mood Frog',
      'icon': Icons.emoji_emotions,
      'widget': const MoodFrog(),
    },
    {
      'title': 'Fake IQ Test',
      'icon': Icons.psychology,
      'widget': const FakeIQTest(),
    },
    {
      'title': 'Stress Button',
      'icon': Icons.volcano,
      'widget': const StressButton(),
    },
    {
      'title': 'Fake Loading',
      'icon': Icons.hourglass_empty,
      'widget': const EnhancedFakeLoading(),
    },
    {
      'title': 'Cat Button',
      'icon': Icons.pets,
      'widget': const CatButton(),
    },
    {
      'title': 'Dance Random',
      'icon': Icons.music_note,
      'widget': const EnhancedDanceRandom(),
    },
    {
      'title': 'Infinite Timer',
      'icon': Icons.timer,
      'widget': const EnhancedInfiniteTimer(),
    },
    {
      'title': 'Fake Hacker',
      'icon': Icons.computer,
      'widget': const EnhancedFakeHacker(),
    },
    {
      'title': 'Day Predictor',
      'icon': Icons.calendar_today,
      'widget': const day_predictor.DayPredictor(),
    },
    {
      'title': 'Death Countdown',
      'icon': Icons.timer_off,
      'widget': const DeathCountdown(),
    },
    {
      'title': 'Spinner Fate',
      'icon': Icons.explore,
      'widget': const SpinnerFate(),
    },
    {
      'title': 'Mystery Box',
      'icon': Icons.card_giftcard,
      'widget': const MysteryBox(),
    },
  ];
  // Function to handle tap with haptic feedback
  Future<void> _onToolTap(BuildContext context, Widget widget, String title) async {
    // Provide haptic feedback if available
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(duration: 30);
    }
    
    // Navigate to the tool
    if (!context.mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(title),
          ),
          body: widget,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isPortrait = screenSize.height > screenSize.width;
    final crossAxisCount = isPortrait ? 2 : 3;
    final padding = screenSize.shortestSide * 0.03;
    
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final itemHeight = (constraints.maxHeight - (padding * 2)) / 4;
          
          return GridView.builder(
            padding: EdgeInsets.all(padding),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: padding,
              mainAxisSpacing: padding,
              childAspectRatio: 1.5,
              mainAxisExtent: itemHeight,
            ),
            itemCount: tools.length,
            itemBuilder: (context, index) {
              final tool = tools[index];
              return ToolButton(
                title: tool['title'] as String,
                icon: tool['icon'] as IconData,
                onTap: () => _onToolTap(
                  context,
                  tool['widget'] as Widget,
                  tool['title'] as String,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
