import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class SEBalanceCard extends StatelessWidget {
  final String name;
  final String amount;
  final bool owesYou;
  final double net;
  final double sw;
  final double sh;

  const SEBalanceCard({
    super.key,
    required this.name,
    required this.amount,
    required this.owesYou,
    required this.net,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = owesYou ? SEColors.positive : SEColors.negative;
    final badgeLabel = owesYou ? 'OWES YOU' : 'YOU OWE';
    final badgeBg = owesYou
        ? SEColors.positive.withValues(alpha: 0.12)
        : SEColors.negative.withValues(alpha: 0.10);

    return Container(
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: BorderRadius.circular(sw * 0.04),
        border: Border.all(color: SEColors.inputBorder, width: 1.0),
      ),
      child: Row(
        children: [
          // Accent bar
          Container(
            width: sw * 0.010,
            height: sh * 0.14,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(sw * 0.04),
                bottomLeft: Radius.circular(sw * 0.04),
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.042,
                vertical: sh * 0.018,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  Container(
                    width: sw * 0.116,
                    height: sw * 0.116,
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
                      name[0].toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: sw * 0.048,
                        fontWeight: FontWeight.w700,
                        color: SEColors.primaryLight,
                      ),
                    ),
                  ),
                  SizedBox(width: sw * 0.036),

                  // Name + badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.042,
                            fontWeight: FontWeight.w600,
                            color: SEColors.textPrimary,
                          ),
                        ),
                        if (net.abs() > 0.01) ...[
                          SizedBox(height: sh * 0.005),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: sw * 0.022,
                              vertical: sh * 0.004,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(sw * 0.012),
                            ),
                            child: Text(
                              badgeLabel,
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: sw * 0.024,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Amount
                  Text(
                    amount,
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: sw * 0.052,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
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
