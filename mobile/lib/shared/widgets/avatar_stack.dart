import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEAvatarStack extends StatelessWidget {
  final List<String> names;
  final int maxVisible;
  final double sw;

  const SEAvatarStack({
    super.key,
    required this.names,
    required this.sw,
    this.maxVisible = 3,
  });

  @override
  Widget build(BuildContext context) {
    final visible = names.take(maxVisible).toList();
    final overflow = names.length - maxVisible;
    final size = sw * 0.086;
    final step = sw * 0.060;

    final totalWidth =
        size + (visible.length - 1) * step + (overflow > 0 ? step : 0);

    return SizedBox(
      height: size,
      width: totalWidth,
      child: Stack(
        children: [
          ...visible.asMap().entries.map((e) {
            return Positioned(
              left: e.key * step,
              child: _avatar(e.value, size),
            );
          }),
          if (overflow > 0)
            Positioned(
              left: visible.length * step,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: SEColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: SEColors.background,
                    width: sw * 0.005,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$overflow',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: sw * 0.026,
                    fontWeight: FontWeight.w700,
                    color: SEColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatar(String name, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SEColors.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: SEColors.background, width: sw * 0.005),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: sw * 0.030,
          fontWeight: FontWeight.w700,
          color: SEColors.primaryLight,
        ),
      ),
    );
  }
}
