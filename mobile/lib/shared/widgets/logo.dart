import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

/// SplitEase logo — geometric split-mark with editorial wordmark
class SplitEaseLogo extends StatelessWidget {
  final double sw;
  final bool showText;
  final bool horizontal;
  final bool light;

  const SplitEaseLogo({
    super.key,
    required this.sw,
    this.showText = true,
    this.horizontal = false,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final mark = _SplitMark(sw: sw, light: light);

    if (!showText) return mark;

    final wordmark = _Wordmark(sw: sw, light: light);

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          mark,
          SizedBox(width: sw * 0.022),
          wordmark,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SplitMark(sw: sw, light: light, large: true),
        SizedBox(height: sw * 0.028),
        wordmark,
      ],
    );
  }
}

class _SplitMark extends StatelessWidget {
  final double sw;
  final bool light;
  final bool large;

  const _SplitMark({required this.sw, required this.light, this.large = false});

  @override
  Widget build(BuildContext context) {
    final size = large ? sw * 0.16 : sw * 0.10;
    final accent = light ? Colors.white : SEColors.primary;
    final bg = light
        ? Colors.white.withValues(alpha: 0.12)
        : SEColors.primary.withValues(alpha: 0.08);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: accent.withValues(alpha: 0.3), width: 1.0),
      ),
      child: CustomPaint(
        painter: _SplitMarkPainter(color: accent, size: size),
      ),
    );
  }
}

class _SplitMarkPainter extends CustomPainter {
  final Color color;
  final double size;

  const _SplitMarkPainter({required this.color, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final cx = canvasSize.width / 2;
    final cy = canvasSize.height / 2;
    final r = size * 0.22;
    final thick = size * 0.065;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Left block
    final leftRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx - r * 0.9, cy),
        width: r * 0.9,
        height: r * 1.6,
      ),
      Radius.circular(thick * 0.5),
    );
    canvas.drawRRect(leftRect, paint);

    // Right block (offset down slightly — the "split")
    final rightRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx + r * 0.9, cy + r * 0.3),
        width: r * 0.9,
        height: r * 1.6,
      ),
      Radius.circular(thick * 0.5),
    );
    canvas.drawRRect(rightRect, paint);

    // Divider line
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = thick * 0.35
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - r * 0.1, cy - r * 0.55),
      Offset(cx + r * 0.1, cy + r * 0.85),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_SplitMarkPainter old) => old.color != color;
}

class _Wordmark extends StatelessWidget {
  final double sw;
  final bool light;

  const _Wordmark({required this.sw, required this.light});

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : SEColors.textPrimary;
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Split',
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: sw * 0.058,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          TextSpan(
            text: 'Ease',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.058,
              fontWeight: FontWeight.w300,
              color: light
                  ? Colors.white.withValues(alpha: 0.85)
                  : SEColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
