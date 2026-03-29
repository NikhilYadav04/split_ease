import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SETextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final double sw;
  final double sh;
  final bool isTablet;
  final bool isRequired;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final bool underline;

  const SETextField({
    super.key,
    required this.label,
    required this.hint,
    required this.sw,
    required this.sh,
    this.controller,
    this.isTablet = false,
    this.isRequired = false,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.underline = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelSize = isTablet ? sw * 0.022 : sw * 0.028;
    final fieldSize = isTablet ? sw * 0.030 : sw * 0.038;
    final radius = sw * 0.028;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row
        Row(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: labelSize,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.4,
                color: SEColors.textMuted,
              ),
            ),
            if (isRequired) ...[
              SizedBox(width: sw * 0.008),
              Text(
                '*',
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  color: SEColors.primary,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: sh * 0.010),

        TextFormField(
          controller: controller,
          obscureText: obscureText,
          maxLines: obscureText ? 1 : maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: fieldSize,
            fontWeight: FontWeight.w400,
            color: SEColors.textPrimary,
          ),
          cursorColor: SEColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: fieldSize,
              color: SEColors.textMuted,
            ),
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: EdgeInsets.only(
                      left: sw * 0.040,
                      right: sw * 0.025,
                    ),
                    child: prefixIcon,
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: SEColors.surfaceDeep,
            contentPadding: EdgeInsets.symmetric(
              horizontal: sw * 0.045,
              vertical: sh * 0.020,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius),
              borderSide: const BorderSide(
                color: SEColors.inputBorder,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius),
              borderSide: const BorderSide(
                color: SEColors.inputBorder,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius),
              borderSide: const BorderSide(
                color: SEColors.inputBorderFocus,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius),
              borderSide: const BorderSide(
                color: SEColors.negative,
                width: 1.0,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius),
              borderSide: const BorderSide(
                color: SEColors.negative,
                width: 1.5,
              ),
            ),
            errorStyle: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.028,
              color: SEColors.negative,
            ),
          ),
        ),
      ],
    );
  }
}
