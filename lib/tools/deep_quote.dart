import 'dart:math';
import 'package:flutter/material.dart';

class DeepQuote extends StatefulWidget {
  const DeepQuote({super.key});

  @override
  State<DeepQuote> createState() => _DeepQuoteState();
}

class _DeepQuoteState extends State<DeepQuote> {
  final quotes = [
    'The sky is only blue when it’s not red.',
    'You can’t run from your reflection, unless it’s offline.',
    'Time is just a poorly coded loop.',
    'Dreams are unpaid subscriptions.',
    'Blink. Now you’re older.'
  ];
  String quote = 'Tap for wisdom.';

  void generate() {
    setState(() {
      quote = quotes[Random().nextInt(quotes.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(quote, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: generate, child: const Text('Enlighten Me'))
    ]);
  }
}
