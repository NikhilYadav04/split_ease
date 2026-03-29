import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEStatusBadge extends StatelessWidget {
  final String status;
  final double sw;
  final double sh;

  const SEStatusBadge({
    super.key,
    required this.status,
    required this.sw,
    required this.sh,
  });

  static Color _bg(String s) {
    switch (s.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFFF6B6B).withValues(alpha: 0.12);
      case 'SETTLE UP':
        return const Color(0xFF6C63FF).withValues(alpha: 0.12);
      case 'COMPLETED':
        return const Color(0xFF4ADE80).withValues(alpha: 0.10);
      case 'SETTLED':
        return const Color(0xFF4ADE80).withValues(alpha: 0.10);
      default:
        return const Color(0xFF6C63FF).withValues(alpha: 0.10);
    }
  }

  static Color _fg(String s) {
    switch (s.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFFF6B6B);
      case 'SETTLE UP':
        return const Color(0xFF8F88FF);
      case 'COMPLETED':
        return const Color(0xFF4ADE80);
      case 'SETTLED':
        return const Color(0xFF4ADE80);
      default:
        return SEColors.primaryLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bg(status);
    final fg = _fg(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.020,
        vertical: sh * 0.004,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(sw * 0.014),
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 0.8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: sw * 0.024,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: fg,
        ),
      ),
    );
  }
}
