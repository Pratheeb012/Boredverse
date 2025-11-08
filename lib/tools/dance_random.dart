import 'dart:math';
import 'package:flutter/material.dart';

class DanceRandom extends StatefulWidget {
  const DanceRandom({super.key});

  @override
  State<DanceRandom> createState() => _DanceRandomState();
}

class _DanceRandomState extends State<DanceRandom> {
  double pos = 0;

  void dance() {
    setState(() => pos = Random().nextDouble() * 200);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            left: pos,
            top: pos / 2,
            child: const Icon(Icons.circle, size: 60, color: Colors.pinkAccent),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ElevatedButton(onPressed: dance, child: const Text('Dance!')),
          )
        ],
      ),
    );
  }
}
