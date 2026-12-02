import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimationsPage extends StatefulWidget {
  const AnimationsPage({super.key});

  @override
  State<AnimationsPage> createState() => _AnimationsPageState();
}

class _AnimationsPageState extends State<AnimationsPage>
    with SingleTickerProviderStateMixin {
  // Required for the AnimatedBuilder example
  late final AnimationController _controller;

  // Required for the TweenAnimationBuilder example
  int _tweenValue = 0;
  late Timer _tweenTimer;

  @override
  void initState() {
    super.initState();

    // Start the explicit animation
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Start the tween animation
    _tweenTimer = Timer.periodic(
      const Duration(milliseconds: 30),
      (timer) {
        setState(() {
          _tweenValue = _tweenValue == 1000 ? 1 : _tweenValue + 1;
        });
      },
    );
  }

  @override
  void dispose() {
    // Need to dispose of any controllers, etc. here
    _controller.dispose();
    _tweenTimer.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animations'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Custom animation with AnimatedBuilder
            AnimatedBuilder(
              animation: _controller,
              child: const Text('Rotate Animation'),
              builder: (BuildContext context, Widget? child) {
                return Transform.rotate(
                  angle: _controller.value * (2 * math.pi),
                  child: child,
                );
              },
            ),
            const SizedBox(height: 102.0),
            // Using a builder, still some manual work to do, but not as much
            TweenAnimationBuilder(
              tween: IntTween(
                begin: 0,
                end: _tweenValue,
              ),
              duration: const Duration(milliseconds: 30),
              builder: (_, int? value, __) {
                double val = value! / 100.0;
                return Transform.rotate(
                  angle: val * (2 * math.pi),
                  child: const Text('Tween Builder Rotation'),
                );
              },
            ),
            const SizedBox(height: 102.0),
            // Implicitly animated widget example
            RotationTransition(
              //turns: _controller,
              // Create an animation to change the visual appearance
              turns: CurvedAnimation(
                parent: _controller,
                curve: Curves.elasticInOut,
              ),
              child: const Text('RotationTransition'),
            ),
          ],
        ),
      ),
    );
  }
}
