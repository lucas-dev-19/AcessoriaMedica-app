import 'dart:async';
import 'package:flutter/material.dart';

class OfflineAnimation extends StatefulWidget {
  const OfflineAnimation({super.key});

  @override
  State<OfflineAnimation> createState() => _OfflineAnimationState();
}

class _OfflineAnimationState extends State<OfflineAnimation> {
  final List<String> frames = [
    'assets/images/offline_1.png',
    'assets/images/offline_2.png',
  ];

  int frameIndex = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;

      setState(() {
        frameIndex = (frameIndex + 1) % frames.length;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      frames[frameIndex],
      width: 180,
      height: 180,
      fit: BoxFit.contain,
    );
  }
}
