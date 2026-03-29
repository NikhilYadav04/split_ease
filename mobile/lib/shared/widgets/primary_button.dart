import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double sw;
  final double sh;
  final bool isTablet;
  final bool isLoading;
  final IconData? icon;
  final bool outlined;
  final bool accent; // acid-lime accent variant

  const SEPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.sw,
    required this.sh,
    this.isTablet = false,
    this.isLoading = false,
    this.icon,
    this.outlined = false,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = sh * 0.068;
    final radius = BorderRadius.circular(sw * 0.028);
    final fontSize = isTablet ? sw * 0.030 : sw * 0.038;

    Color? textColor;
    BoxDecoration deco;

    if (accent) {
      textColor = SEColors.textDark;
      deco = BoxDecoration(
        gradient: SEColors.accentGradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: SEColors.accent.withValues(alpha: 0.28),
            blurRadius: sw * 0.06,
            offset: Offset(0, sh * 0.008),
          ),
        ],
      );
    } else if (outlined) {
      textColor = SEColors.textPrimary;
      deco = BoxDecoration(
        color: Colors.transparent,
        borderRadius: radius,
        border: Border.all(color: SEColors.greyLight, width: 1.0),
      );
    } else {
      textColor = Colors.white;
      deco = BoxDecoration(
        gradient: SEColors.primaryGradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: SEColors.primary.withValues(alpha: 0.30),
            blurRadius: sw * 0.06,
            offset: Offset(0, sh * 0.010),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: radius,
          splashColor: Colors.white.withValues(alpha: 0.08),
          highlightColor: Colors.white.withValues(alpha: 0.04),
          child: Ink(
            decoration: deco,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: sw * 0.05,
                      height: sw * 0.05,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: textColor,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: textColor, size: sw * 0.045),
                          SizedBox(width: sw * 0.022),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
