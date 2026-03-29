import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SESettlementRow extends StatelessWidget {
  final String fromName;
  final String toName;
  final String amount;
  final String description;
  final VoidCallback onMarkSettled;
  final bool isSettled;
  final double sw;
  final double sh;

  const SESettlementRow({
    super.key,
    required this.fromName,
    required this.toName,
    required this.amount,
    required this.description,
    required this.onMarkSettled,
    required this.sw,
    required this.sh,
    this.isSettled = false,
  });

  Widget _avatar(String name, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SEColors.primary.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(
          color: SEColors.primary.withValues(alpha: 0.20),
          width: 1.0,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: size * 0.40,
          fontWeight: FontWeight.w700,
          color: SEColors.primaryLight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = sw * 0.096;

    return Container(
      padding: EdgeInsets.all(sw * 0.042),
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.04),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row — avatars + amount
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Overlapping avatars
              SizedBox(
                width: avatarSize + sw * 0.064,
                height: avatarSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _avatar(fromName, avatarSize),
                    Positioned(
                      left: sw * 0.064,
                      child: _avatar(toName, avatarSize),
                    ),
                  ],
                ),
              ),
              SizedBox(width: sw * 0.034),

              // Names + description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          fromName,
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.038,
                            fontWeight: FontWeight.w600,
                            color: SEColors.textPrimary,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: sw * 0.016),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: sw * 0.034,
                            color: SEColors.textMuted,
                          ),
                        ),
                        Text(
                          toName,
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.038,
                            fontWeight: FontWeight.w600,
                            color: SEColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: sh * 0.003),
                    Text(
                      description,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.030,
                        fontWeight: FontWeight.w400,
                        color: SEColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Amount
              Text(
                amount,
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: sw * 0.050,
                  fontWeight: FontWeight.w700,
                  color: SEColors.textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: sh * 0.018),
          Divider(color: SEColors.divider, thickness: 1, height: 1),
          SizedBox(height: sh * 0.016),

          // Action button — full width
          GestureDetector(
            onTap: isSettled ? null : onMarkSettled,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: double.infinity,
              height: sh * 0.050,
              decoration: BoxDecoration(
                color: isSettled
                    ? SEColors.positive.withValues(alpha: 0.12)
                    : SEColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(sw * 0.025),
                border: Border.all(
                  color: isSettled
                      ? SEColors.positive.withValues(alpha: 0.30)
                      : SEColors.primary.withValues(alpha: 0.30),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSettled
                        ? Icons.check_circle_rounded
                        : Icons.handshake_outlined,
                    size: sw * 0.040,
                    color: isSettled
                        ? SEColors.positive
                        : SEColors.primaryLight,
                  ),
                  SizedBox(width: sw * 0.018),
                  Text(
                    isSettled ? 'Settled' : 'Mark as Settled',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: sw * 0.034,
                      fontWeight: FontWeight.w600,
                      color: isSettled
                          ? SEColors.positive
                          : SEColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
