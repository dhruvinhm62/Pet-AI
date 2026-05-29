import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class UnderlineTapText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final VoidCallback onTap;
  final Duration underlineDuration;

  const UnderlineTapText({
    super.key,
    required this.text,
    required this.onTap,
    this.style,
    this.underlineDuration = const Duration(milliseconds: 100),
  });

  @override
  State<UnderlineTapText> createState() => _UnderlineTapTextState();
}

class _UnderlineTapTextState extends State<UnderlineTapText> {
  bool _isUnderlined = false;

  void _handleTap() {
    setState(() => _isUnderlined = true);

    Future.delayed(widget.underlineDuration, () {
      setState(() => _isUnderlined = false);
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: widget.text,
        style: widget.style?.copyWith(
              decoration: _isUnderlined ? TextDecoration.underline : TextDecoration.none,
            ) ??
            TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black,
              decoration: _isUnderlined ? TextDecoration.underline : TextDecoration.none,
            ),
        recognizer: TapGestureRecognizer()..onTap = _handleTap,
      ),
    );
  }
}
