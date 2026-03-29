import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEShimmerCard extends StatefulWidget {
  final double sw;
  final double sh;
  final double height;
  final double borderRadius;

  const SEShimmerCard({
    super.key,
    required this.sw,
    required this.sh,
    required this.height,
    required this.borderRadius,
  });

  @override
  State<SEShimmerCard> createState() => _SEShimmerCardState();
}

class _SEShimmerCardState extends State<SEShimmerCard> {
  bool _toggle = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -1.0, end: 2.0),
      duration: const Duration(milliseconds: 1200),
      onEnd: () {
        if (mounted) setState(() => _toggle = !_toggle);
      },
      key: ValueKey(_toggle),
      builder: (context, value, _) {
        return Container(
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(value - 1, 0),
              end: Alignment(value, 0),
              colors: [
                SEColors.greyLight.withValues(alpha: 0.5),
                SEColors.surface,
                SEColors.greyLight.withValues(alpha: 0.5),
              ],
            ),
          ),
        );
      },
    );
  }
}
