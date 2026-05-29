import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class AiLoadingText extends StatefulWidget {
  final List<String> texts;
  final bool isLoading;

  const AiLoadingText({
    super.key,
    required this.texts,
    required this.isLoading,
  });

  @override
  State<AiLoadingText> createState() => _AiLoadingTextState();
}

class _AiLoadingTextState extends State<AiLoadingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scale = Tween(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _opacity = Tween(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _startTextLoop();
  }

  void _startTextLoop() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!widget.isLoading) {
        timer.cancel();
        return;
      }
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.texts.length;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AiLoadingText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isLoading && (_timer == null || !_timer!.isActive)) {
      _startTextLoop();
    }

    if (!widget.isLoading) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) return const SizedBox();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: child,
          ),
          child: Text(
            widget.texts[_currentIndex],
            key: ValueKey(_currentIndex),
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 7),
        AnimatedBuilder(
          animation: _controller,
          builder: (_, child) {
            return Opacity(
              opacity: _opacity.value,
              child: Transform.scale(scale: _scale.value, child: child),
            );
          },
          child: SvgPicture.asset(
            'assets/svgs/sparkels.svg',
            width: 19,
            height: 19,
          ),
        ),
      ],
    );
  }
}
