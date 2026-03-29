import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import 'primary_button.dart';

class SEEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final double sw;
  final double sh;

  const SEEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.sw,
    required this.sh,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    final circleSize = sw * 0.26;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: sh * 0.06, horizontal: sw * 0.06),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon container — two rings
          SizedBox(
            width: circleSize,
            height: circleSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: circleSize,
                  height: circleSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SEColors.primary.withValues(alpha: 0.10),
                      width: 1.0,
                    ),
                  ),
                ),
                // Inner fill
                Container(
                  width: circleSize * 0.70,
                  height: circleSize * 0.70,
                  decoration: BoxDecoration(
                    color: SEColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SEColors.primary.withValues(alpha: 0.16),
                      width: 1.0,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: sw * 0.10,
                    color: SEColors.primary.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: sh * 0.028),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontStyle: FontStyle.italic,
              fontSize: sw * 0.050,
              fontWeight: FontWeight.w700,
              color: SEColors.textPrimary,
            ),
          ),
          SizedBox(height: sh * 0.008),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.034,
              fontWeight: FontWeight.w400,
              color: SEColors.textSecondary,
              height: 1.5,
            ),
          ),

          if (ctaLabel != null) ...[
            SizedBox(height: sh * 0.034),
            SEPrimaryButton(
              label: ctaLabel!,
              onTap: onCta,
              sw: sw,
              sh: sh,
              accent: true,
            ),
          ],
        ],
      ),
    );
  }
}
