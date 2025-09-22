import 'package:flutter/material.dart';

class AnimatedScreensaverWrapper extends StatefulWidget {
  final Widget child;

  const AnimatedScreensaverWrapper({super.key, required this.child});

  @override
  _AnimatedScreensaverWrapperState createState() => _AnimatedScreensaverWrapperState();
}

class _AnimatedScreensaverWrapperState extends State<AnimatedScreensaverWrapper> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _animationPlayed = false;

  @override
  void initState() {
    super.initState();

    // Initialize the AnimationController
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Define the animation curve
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutExpo,
    );

    // Start the animation
    _controller.forward();

    // Set a listener to update the flag when the animation completes
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _animationPlayed = true;
        });
      }
    });
  }

  @override
  void dispose() {
    // Dispose of the controller when the widget is disposed
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.identity()
            ..translate(
              0.0,
              0.0,
              -200 * (1 - _animation.value), // Z-axis translation
            )
            ..scale(_animation.value), // Scale
          alignment: Alignment.center,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
