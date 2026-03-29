import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/network/auth_service.dart';

/// Circular avatar that shows the logged-in user's first initial.
/// Reads from [AuthService] once on build; shows 'A' while loading.
class SEUserAvatar extends StatelessWidget {
  final double sw;
  const SEUserAvatar({super.key, required this.sw});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: AuthService.instance.getUser(),
      builder: (context, snapshot) {
        final name = snapshot.data?['name'] as String? ?? '';
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';
        return Container(
          width: sw * 0.096,
          height: sw * 0.096,
          decoration: BoxDecoration(
            color: SEColors.primary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: SEColors.primary.withValues(alpha: 0.30),
              width: 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.036,
              fontWeight: FontWeight.w700,
              color: SEColors.primaryLight,
            ),
          ),
        );
      },
    );
  }
}
