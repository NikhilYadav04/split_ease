import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SECategoryBadge extends StatelessWidget {
  final String label;
  final double sw;
  final double sh;

  const SECategoryBadge({
    super.key,
    required this.label,
    required this.sw,
    required this.sh,
  });

  static Color _bg(String l) {
    switch (l.toUpperCase()) {
      case 'TRAVEL':
        return const Color(0xFF6C63FF).withValues(alpha: 0.12);
      case 'FOOD':
      case 'DINING':
        return const Color(0xFFEF9F27).withValues(alpha: 0.12);
      case 'HOUSEHOLD':
      case 'HOME':
        return const Color(0xFF5DCAA5).withValues(alpha: 0.12);
      case 'FUN':
        return const Color(0xFFD4537E).withValues(alpha: 0.12);
      case 'LODGING':
        return const Color(0xFF378ADD).withValues(alpha: 0.12);
      default:
        return const Color(0xFF6C63FF).withValues(alpha: 0.10);
    }
  }

  static Color _fg(String l) {
    switch (l.toUpperCase()) {
      case 'TRAVEL':
        return const Color(0xFF8F88FF);
      case 'FOOD':
      case 'DINING':
        return const Color(0xFFEF9F27);
      case 'HOUSEHOLD':
      case 'HOME':
        return const Color(0xFF5DCAA5);
      case 'FUN':
        return const Color(0xFFD4537E);
      case 'LODGING':
        return const Color(0xFF378ADD);
      default:
        return SEColors.primaryLight;
    }
  }

  static IconData _icon(String l) {
    switch (l.toUpperCase()) {
      case 'TRAVEL':
        return Icons.flight_rounded;
      case 'FOOD':
      case 'DINING':
        return Icons.restaurant_rounded;
      case 'HOUSEHOLD':
      case 'HOME':
        return Icons.home_outlined;
      case 'FUN':
        return Icons.movie_outlined;
      case 'LODGING':
        return Icons.hotel_rounded;
      default:
        return Icons.tag_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bg(label);
    final fg = _fg(label);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.022,
        vertical: sh * 0.005,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(sw * 0.014),
        border: Border.all(color: fg.withValues(alpha: 0.28), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon(label), size: sw * 0.030, color: fg),
          SizedBox(width: sw * 0.012),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.022,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
