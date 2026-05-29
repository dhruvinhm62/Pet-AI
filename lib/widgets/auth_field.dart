import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AuthField extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final bool isPassword;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final Iterable<String>? autofillHints;

  const AuthField({
    super.key,
    required this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.onChanged,
    this.autofillHints,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late FocusNode _focusNode;
  bool _obscureText = true;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
    widget.controller?.addListener(_handleTextChange);
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && widget.controller?.text.isNotEmpty == true) {
      setState(() => _hasInteracted = true);
    }
    setState(() {});
  }

  void _handleTextChange() {
    if (_hasInteracted || _focusNode.hasFocus) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (widget.focusNode == null) _focusNode.dispose();
    widget.controller?.removeListener(_handleTextChange);
    super.dispose();
  }

  bool get _showError => _hasInteracted && widget.validator != null;

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller?.text.isNotEmpty == true;

    return TextSelectionTheme(
      data: TextSelectionThemeData(
        selectionColor: Colors.blue.withOpacity(0.3), 
        selectionHandleColor: Colors.black,         
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: widget.keyboardType,
        obscureText: widget.isPassword ? _obscureText : false,
        autofillHints: widget.autofillHints,
        cursorColor: AppColors.black,
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.black,
        ),
        onChanged: (value) {
          widget.onChanged?.call(value);
          if (_hasInteracted) {
            setState(() {});
          }
        },
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        autovalidateMode: AutovalidateMode.disabled,
        validator: _showError ? widget.validator : null,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.grey4,
          ),
          filled: true,
          fillColor: Colors.white,
          errorStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: Colors.red,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          suffixIcon: widget.isPassword && hasText
              ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.black,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                )
              : null,
        ),
      ),
    );
  }
}
