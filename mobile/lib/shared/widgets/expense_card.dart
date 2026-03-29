import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEExpenseCard extends StatelessWidget {
  final String name;
  final String paidBy;
  final String amount;
  final String category;
  final double sw;
  final double sh;
  final bool isTablet;
  final VoidCallback? onTap;

  const SEExpenseCard({
    super.key,
    required this.name,
    required this.paidBy,
    required this.amount,
    required this.category,
    required this.sw,
    required this.sh,
    this.isTablet = false,
    this.onTap,
  });

  // ── Category helpers ────────────────────────────────────────────────────────

  static IconData _icon(String cat) {
    switch (cat.toUpperCase()) {
      case 'FOOD':
      case 'DINING':
        return Icons.restaurant_rounded;
      case 'TRAVEL':
        return Icons.flight_rounded;
      case 'STAY':
      case 'LODGING':
        return Icons.hotel_rounded;
      case 'ACTIVITIES':
      case 'FUN':
        return Icons.local_activity_rounded;
      case 'SHOPPING':
      case 'GROCERIES':
        return Icons.shopping_bag_rounded;
      case 'TRANSPORT':
        return Icons.directions_car_rounded;
      case 'HOUSEHOLD':
        return Icons.home_outlined;
      case 'OTHERS':
        return Icons.more_horiz_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  // Icon bg — dark translucent tints matching the category hue
  static Color _iconBg(String cat) {
    switch (cat.toUpperCase()) {
      case 'FOOD':
      case 'DINING':
        return const Color(0xFFEF9F27).withValues(alpha: 0.12);
      case 'TRAVEL':
        return const Color(0xFF6C63FF).withValues(alpha: 0.12);
      case 'STAY':
      case 'LODGING':
        return const Color(0xFF378ADD).withValues(alpha: 0.12);
      case 'ACTIVITIES':
      case 'FUN':
        return const Color(0xFFD4537E).withValues(alpha: 0.12);
      case 'SHOPPING':
      case 'GROCERIES':
        return const Color(0xFF4ADE80).withValues(alpha: 0.12);
      case 'TRANSPORT':
        return const Color(0xFFD85A30).withValues(alpha: 0.12);
      case 'HOUSEHOLD':
        return const Color(0xFF5DCAA5).withValues(alpha: 0.12);
      case 'OTHERS':
      default:
        return const Color(0xFF6C63FF).withValues(alpha: 0.12);
    }
  }

  static Color _iconColor(String cat) {
    switch (cat.toUpperCase()) {
      case 'FOOD':
      case 'DINING':
        return const Color(0xFFEF9F27);
      case 'TRAVEL':
        return const Color(0xFF8F88FF);
      case 'STAY':
      case 'LODGING':
        return const Color(0xFF378ADD);
      case 'ACTIVITIES':
      case 'FUN':
        return const Color(0xFFD4537E);
      case 'SHOPPING':
      case 'GROCERIES':
        return const Color(0xFF4ADE80);
      case 'TRANSPORT':
        return const Color(0xFFD85A30);
      case 'HOUSEHOLD':
        return const Color(0xFF5DCAA5);
      case 'OTHERS':
      default:
        return SEColors.primaryLight;
    }
  }

  // Public aliases for reuse
  static IconData categoryIcon(String cat) => _icon(cat);
  static Color iconBgColor(String cat) => _iconBg(cat);
  static Color iconFgColor(String cat) => _iconColor(cat);

  @override
  Widget build(BuildContext context) {
    final iconBg = _iconBg(category);
    final iconClr = _iconColor(category);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sw * 0.042,
          vertical: sh * 0.018,
        ),
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.036),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        child: Row(
          children: [
            // Category icon container
            Container(
              width: sw * 0.118,
              height: sw * 0.118,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(sw * 0.028),
                border: Border.all(
                  color: iconClr.withValues(alpha: 0.22),
                  width: 1.0,
                ),
              ),
              child: Icon(_icon(category), color: iconClr, size: sw * 0.050),
            ),
            SizedBox(width: sw * 0.036),

            // Name + paid by
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.040,
                      fontWeight: FontWeight.w600,
                      color: SEColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: sh * 0.004),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.032,
                        color: SEColors.textSecondary,
                      ),
                      children: [
                        const TextSpan(text: 'Paid by '),
                        TextSpan(
                          text: paidBy,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: SEColors.primaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: sw * 0.020),

            // Amount + category label
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: sw * 0.046,
                    fontWeight: FontWeight.w700,
                    color: SEColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: sh * 0.003),
                Text(
                  category.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.024,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: iconClr,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
