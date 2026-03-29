import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEBottomNav extends StatelessWidget {
  final int currentIndex;
  final double sw;
  final double sh;
  final Function(int) onTap;

  const SEBottomNav({
    super.key,
    required this.currentIndex,
    required this.sw,
    required this.sh,
    required this.onTap,
  });

  static const _items = [
    (icon: Icons.grid_view_rounded, label: 'Groups'),
    (icon: Icons.receipt_long_rounded, label: 'Activity'),
    (icon: Icons.person_rounded, label: 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: sh * 0.082,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        border: const Border(
          top: BorderSide(color: SEColors.divider, width: 1.0),
        ),
      ),
      child: Row(
        children: List.generate(_items.length, (i) {
          final selected = i == currentIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: sw * 0.12,
                    height: sw * 0.072,
                    decoration: BoxDecoration(
                      color: selected
                          ? SEColors.primary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(sw * 0.04),
                    ),
                    child: Icon(
                      _items[i].icon,
                      size: sw * 0.052,
                      color: selected ? SEColors.primary : SEColors.textMuted,
                    ),
                  ),
                  SizedBox(height: sh * 0.004),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.026,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected
                          ? SEColors.primaryLight
                          : SEColors.textMuted,
                    ),
                    child: Text(_items[i].label),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
