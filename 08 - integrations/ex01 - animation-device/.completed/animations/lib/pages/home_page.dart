import 'dart:math' as math;
import 'package:flutter/material.dart';
// import 'package:week_09_animations/widgets/rainbow_button.dart';

import 'animations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transformations'),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Animations page',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AnimationsPage(),
            ),
          );
        },
        child: const Icon(Icons.play_arrow),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // const RainbowButton(
            //   child: Text('Rainbow Button'),
            // ),
            // Basic transformations (i.e. translate, rotate, and scale)
            // can be accomplished via Transform widget
            Transform.rotate(
              // Rotate by 30 degrees
              angle: 30 * (math.pi / 180),
              child: const Text('Rotate only'),
            ),
            // Transforms can be nested
            Transform.scale(
              scale: 1.5,
              child: Transform.translate(
                offset: const Offset(0.0, 64.0),
                child: Transform.rotate(
                  angle: -30 * (math.pi / 180),
                  child: const Text('Scale, translate, and rotate'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
