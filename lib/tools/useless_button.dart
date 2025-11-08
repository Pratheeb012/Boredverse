import 'package:flutter/material.dart';

class UselessButton extends StatefulWidget {
  const UselessButton({super.key});

  @override
  State<UselessButton> createState() => _UselessButtonState();
}

class _UselessButtonState extends State<UselessButton> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Pressed $count times. Nothing happened.',
          textAlign: TextAlign.center),
      const SizedBox(height: 12),
      ElevatedButton(
          onPressed: () => setState(() => count++),
          child: const Text('Press me for nothing'))
    ]);
  }
}
