import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isLoading;
  final Color? enabledColor;
  final Color? disabledColor;
  final double? borderRadius;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isEnabled = true,
    this.isLoading = false,
    this.enabledColor,
    this.disabledColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final bool effectiveEnabled = isEnabled && onPressed != null && !isLoading;
    final Color activeColor = enabledColor ?? Colors.black;
    final Color inactiveColor = disabledColor ?? Colors.grey.shade400;
    final double radius = borderRadius ?? 100;

    return SizedBox(
      height: 60,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: effectiveEnabled ? onPressed : null,
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(effectiveEnabled ? activeColor : inactiveColor),
          shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))),
          elevation: MaterialStateProperty.all(0),
          splashFactory: NoSplash.splashFactory,
          overlayColor: MaterialStateProperty.all(Colors.transparent),
        ),
        child: isLoading
            ? const SizedBox(height: 24, width: 24, child: CupertinoActivityIndicator())
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: effectiveEnabled ? Colors.white : Colors.white,
                  ),
                ),
              ),
      ),
    );
  }
}
