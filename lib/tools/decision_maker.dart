import 'dart:math';
import 'package:flutter/material.dart';

class DecisionMaker extends StatefulWidget {
  const DecisionMaker({super.key});

  @override
  State<DecisionMaker> createState() => _DecisionMakerState();
}

class _DecisionMakerState extends State<DecisionMaker> {
  final controller1 = TextEditingController();
  final controller2 = TextEditingController();
  String result = '';

  void decide() {
    setState(() {
      result = Random().nextBool()
          ? controller1.text
          : controller2.text;
      if (result.trim().isEmpty) result = 'Just take a nap instead.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(
        controller: controller1,
        decoration: const InputDecoration(labelText: 'Option 1'),
      ),
      TextField(
        controller: controller2,
        decoration: const InputDecoration(labelText: 'Option 2'),
      ),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: decide, child: const Text('Decide for me')),
      const SizedBox(height: 8),
      Text(result, style: const TextStyle(fontSize: 16))
    ]);
  }
}
