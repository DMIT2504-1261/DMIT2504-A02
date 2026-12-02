import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

// Animations Exercise Problem 1
//
// Create a custom widget that will create an elevated button that will
// continuously change the background color of the button.
class RainbowButton extends StatefulWidget {
  const RainbowButton({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
  });

  final Function? onPressed;
  final Function? onLongPress;
  final Widget child;

  @override
  State<RainbowButton> createState() => _RainbowButtonState();
}

class _RainbowButtonState extends State<RainbowButton>
    with SingleTickerProviderStateMixin {
  late Color _color;

  @override
  void initState() {
    super.initState();
    _color = Colors.red;

    Timer.periodic(
      const Duration(milliseconds: 300),
      (timer) {
        setState(() {
          _color = Color((math.Random().nextDouble() * 0xFFFFFF).toInt())
              .withOpacity(1.0);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: ColorTween(
        begin: Colors.red,
        end: _color,
      ),
      duration: const Duration(seconds: 1),
      child: widget.child,
      builder: (_, Color? color, child) {
        return ElevatedButton(
          onPressed: () {
            widget.onPressed?.call();
          },
          onLongPress: () {
            widget.onLongPress?.call();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
          ),
          child: child,
        );
      },
    );
  }
}
