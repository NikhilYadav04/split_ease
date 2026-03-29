import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SESummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final Widget? subtitleWidget;
  final double sw;
  final double sh;
  final bool isTablet;

  const SESummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.sw,
    required this.sh,
    this.subtitle,
    this.subtitleWidget,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.05,
        vertical: sh * 0.022,
      ),
      decoration: BoxDecoration(
        color: SEColors.surface,
        borderRadius: BorderRadius.circular(sw * 0.04),
        boxShadow: [
          BoxShadow(
            color: SEColors.cardShadow,
            blurRadius: sw * 0.02,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: sw * 0.028,
              fontWeight: FontWeight.w600,
              color: SEColors.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: sh * 0.008),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: isTablet ? sw * 0.055 : sw * 0.065,
              fontWeight: FontWeight.w800,
              color: SEColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: sh * 0.005),
            Text(
              subtitle!,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: sw * 0.032,
                color: SEColors.textSecondary,
              ),
            ),
          ],
          if (subtitleWidget != null) ...[
            SizedBox(height: sh * 0.005),
            subtitleWidget!,
          ],
        ],
      ),
    );
  }
}
