import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final String iconPath;
  final Color fillColor;
  final ValueChanged<String>? onChanged;
  final bool isNumeric;
  final double iconWidth;
  final double iconHeight;
  final Widget? suffix;
  final bool enabled;
  final int? maxLength;

  const CustomTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hintText,
    required this.iconPath,
    required this.fillColor,
    this.onChanged,
    this.isNumeric = false,
    this.iconWidth = 28,
    this.iconHeight = 30,
    this.suffix,
    this.enabled = true,
    this.maxLength,
  });

  Widget _buildIcon(String path) {
    if (path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: iconWidth,
        height: iconHeight,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
      );
    } else {
      return Image.asset(
        path,
        width: iconWidth,
        height: iconHeight,
        fit: BoxFit.contain,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Theme(
        data: Theme.of(context).copyWith(
          textSelectionTheme: const TextSelectionThemeData(
            selectionColor: Colors.lightBlueAccent,
            selectionHandleColor: Colors.black,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: enabled ? onChanged : null,
          cursorColor: Colors.black,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          inputFormatters: [
            if (isNumeric) FilteringTextInputFormatter.digitsOnly,
          ],
          maxLength: maxLength,
          enableSuggestions: !isNumeric,
          autocorrect: !isNumeric,
          enabled: enabled,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF262626),
            ),
            filled: true,
            fillColor: fillColor,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Container(
                width: iconWidth + 16,
                height: iconHeight + 16,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: _buildIcon(iconPath),
              ),
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: iconWidth + 25,
              minHeight: iconHeight + 25,
            ),
            suffixIcon: suffix != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 30),
                    child: suffix,
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 25,
              horizontal: 16,
            ),
          ),
        ),
      ),
    );
  }
}
