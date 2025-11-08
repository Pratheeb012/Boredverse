import 'dart:async';
import 'package:flutter/material.dart';

class InfiniteTimer extends StatefulWidget {
  const InfiniteTimer({super.key});

  @override
  State<InfiniteTimer> createState() => _InfiniteTimerState();
}

class _InfiniteTimerState extends State<InfiniteTimer> {
  int seconds = 0;
  Timer? timer;

  void start() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => seconds++);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Timer: $seconds s (never ends)', style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: start, child: const Text('Start Forever Timer'))
    ]);
  }
}
