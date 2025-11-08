import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class FakeHacker extends StatefulWidget {
  const FakeHacker({super.key});

  @override
  State<FakeHacker> createState() => _FakeHackerState();
}

class _FakeHackerState extends State<FakeHacker> {
  final List<String> logs = [];
  late Timer timer;
  final chars = '01abcdefXYZ#\$@';

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 150), (t) {
      setState(() {
        logs.add(List.generate(30, (_) => chars[Random().nextInt(chars.length)]).join());
        if (logs.length > 40) logs.removeAt(0);
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: ListView(
        children: logs
            .map((e) => Text(e, style: const TextStyle(color: Colors.green, fontFamily: 'monospace')))
            .toList(),
      ),
    );
  }
}
