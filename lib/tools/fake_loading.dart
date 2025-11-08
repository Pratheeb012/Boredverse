import 'dart:async';
import 'package:flutter/material.dart';

class FakeLoading extends StatefulWidget {
  const FakeLoading({super.key});

  @override
  State<FakeLoading> createState() => _FakeLoadingState();
}

class _FakeLoadingState extends State<FakeLoading> {
  double progress = 0;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (progress < 99) {
        setState(() => progress += 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      LinearProgressIndicator(value: progress / 100),
      const SizedBox(height: 12),
      Text('${progress.toInt()}% Complete (never 100)')
    ]);
  }
}
