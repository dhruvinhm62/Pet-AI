import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedNotificationBell extends StatefulWidget {
  const AnimatedNotificationBell({super.key});

  @override
  State<AnimatedNotificationBell> createState() => _AnimatedNotificationBellState();
}

class _AnimatedNotificationBellState extends State<AnimatedNotificationBell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _swingAnimation;
  late Animation<double> _badgeOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _swingAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 25.0 * math.pi / 180), weight: 8.33),
      TweenSequenceItem(tween: Tween(begin: 25.0 * math.pi / 180, end: -20.0 * math.pi / 180), weight: 8.33),
      TweenSequenceItem(tween: Tween(begin: -20.0 * math.pi / 180, end: 15.0 * math.pi / 180), weight: 8.33),
      TweenSequenceItem(tween: Tween(begin: 15.0 * math.pi / 180, end: -10.0 * math.pi / 180), weight: 8.33),
      TweenSequenceItem(tween: Tween(begin: -10.0 * math.pi / 180, end: 5.0 * math.pi / 180), weight: 8.33),
      TweenSequenceItem(tween: Tween(begin: 5.0 * math.pi / 180, end: 0.0), weight: 8.33),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 46.67),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));

    _badgeOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 60),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 25),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 15),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle: _swingAnimation.value,
              alignment: Alignment.topCenter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications, size: 160, color: Color(0xff5a5a5a)),
                  Positioned(
                    right: 4,
                    bottom: 10,
                    child: FadeTransition(
                      opacity: _badgeOpacity,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          "1",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
