import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SECategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final double sw;
  final double sh;
  final VoidCallback onTap;

  const SECategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.sw,
    required this.sh,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: sw * 0.16,
            height: sw * 0.16,
            decoration: BoxDecoration(
              color: selected
                  ? SEColors.primary.withValues(alpha: 0.18)
                  : SEColors.surfaceDeep,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? SEColors.primary.withValues(alpha: 0.50)
                    : SEColors.inputBorder,
                width: selected ? 1.5 : 1.0,
              ),
            ),
            child: Icon(
              icon,
              size: sw * 0.062,
              color: selected ? SEColors.primaryLight : SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.007),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.026,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: selected ? SEColors.primaryLight : SEColors.textMuted,
              letterSpacing: selected ? 0.4 : 0,
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }
}
