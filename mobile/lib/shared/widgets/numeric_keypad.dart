import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SENumericKeypad extends StatelessWidget {
  final String currentValue;
  final ValueChanged<String> onValueChanged;
  final double sw;
  final double sh;

  const SENumericKeypad({
    super.key,
    required this.currentValue,
    required this.onValueChanged,
    required this.sw,
    required this.sh,
  });

  static String formatRaw(String raw) {
    if (raw.isEmpty) return '0.00';
    final cents = int.tryParse(raw) ?? 0;
    final r = cents ~/ 100;
    final p = cents % 100;
    return '${_formatThousands(r)}.${p.toString().padLeft(2, '0')}';
  }

  static String _formatThousands(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final buf = StringBuffer();
    final start = s.length % 3;
    if (start > 0) buf.write(s.substring(0, start));
    for (int i = start; i < s.length; i += 3) {
      if (buf.isNotEmpty) buf.write(',');
      buf.write(s.substring(i, i + 3));
    }
    return buf.toString();
  }

  void _onKey(String key) {
    String raw = currentValue;
    if (key == '⌫') {
      if (raw.isNotEmpty) raw = raw.substring(0, raw.length - 1);
    } else if (key == '000') {
      if (raw.length + 3 <= 8) raw = '${raw}000';
    } else {
      if (raw.length < 8) raw = '$raw$key';
    }
    onValueChanged(raw);
  }

  Widget _key(String label, double sw, double sh) {
    final isBackspace = label == '⌫';
    return Expanded(
      child: SizedBox(
        height: sh * 0.07,
        child: InkWell(
          onTap: () => _onKey(label),
          borderRadius: BorderRadius.circular(sw * 0.03),
          child: Center(
            child: isBackspace
                ? Icon(
                    Icons.backspace_outlined,
                    size: sw * 0.055,
                    color: SEColors.textSecondary,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: sw * 0.048,
                      fontWeight: FontWeight.w600,
                      color: SEColors.textPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['000', '0', '⌫'],
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.02),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: sh * 0.012),
            Row(
              children: rows[i].map((k) => _key(k, sw, sh)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
