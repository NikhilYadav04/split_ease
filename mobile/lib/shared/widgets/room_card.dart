import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import 'category_badge.dart';
import 'avatar_stack.dart';

class SERoomCard extends StatelessWidget {
  final String name;
  final String category;
  final String updatedAt;
  final List<String> memberNames;
  final int memberCount;
  final String totalExpenses;
  final int transactionCount;
  final VoidCallback onTap;
  final double sw;
  final double sh;
  final bool isTablet;

  const SERoomCard({
    super.key,
    required this.name,
    required this.category,
    required this.updatedAt,
    required this.memberNames,
    required this.memberCount,
    required this.totalExpenses,
    required this.transactionCount,
    required this.onTap,
    required this.sw,
    required this.sh,
    this.isTablet = false,
  });

  Color _accentColor() {
    switch (category.toUpperCase()) {
      case 'TRAVEL':
        return const Color(0xFF6C63FF);
      case 'FOOD':
      case 'DINING':
        return const Color(0xFFEF9F27);
      case 'HOUSEHOLD':
      case 'HOME':
        return const Color(0xFF5DCAA5);
      case 'FUN':
        return const Color(0xFFD4537E);
      default:
        return const Color(0xFF6C63FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: SEColors.surfaceDeep,
          borderRadius: BorderRadius.circular(sw * 0.044),
          border: Border.all(color: SEColors.inputBorder, width: 1.0),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(
                width: sw * 0.010,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sw * 0.044),
                    bottomLeft: Radius.circular(sw * 0.044),
                  ),
                ),
              ),

              // Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(sw * 0.044),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name row + badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: isTablet ? sw * 0.036 : sw * 0.042,
                                fontWeight: FontWeight.w700,
                                color: SEColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: sw * 0.020),
                          SECategoryBadge(label: category, sw: sw, sh: sh),
                        ],
                      ),

                      SizedBox(height: sh * 0.005),

                      // Updated time
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: sw * 0.028,
                            color: SEColors.textMuted,
                          ),
                          SizedBox(width: sw * 0.010),
                          Text(
                            updatedAt,
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.030,
                              color: SEColors.textMuted,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: sh * 0.016),

                      // Avatar stack + member count
                      Row(
                        children: [
                          SEAvatarStack(names: memberNames, sw: sw),
                          SizedBox(width: sw * 0.022),
                          Text(
                            '$memberCount members',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.030,
                              color: SEColors.textSecondary,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: sh * 0.014),
                      Divider(color: SEColors.divider, thickness: 1, height: 1),
                      SizedBox(height: sh * 0.014),

                      // Stats row
                      Row(
                        children: [
                          _statCol('Total', totalExpenses, sw, sh),
                          Container(
                            width: 1,
                            height: sh * 0.040,
                            color: SEColors.divider,
                            margin: EdgeInsets.symmetric(
                              horizontal: sw * 0.042,
                            ),
                          ),
                          _statCol(
                            'Expenses',
                            '$transactionCount items',
                            sw,
                            sh,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCol(String label, String value, double sw, double sh) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.022,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
            color: SEColors.textMuted,
          ),
        ),
        SizedBox(height: sh * 0.004),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: sw * 0.040,
            fontWeight: FontWeight.w700,
            color: SEColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
