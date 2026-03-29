import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/category_chip.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../controllers/rooms_controller.dart';

const _roomTypes = [
  {'label': 'TRAVEL', 'icon': Icons.flight_rounded},
  {'label': 'FOOD', 'icon': Icons.restaurant_rounded},
  {'label': 'HOME', 'icon': Icons.home_outlined},
  {'label': 'OTHER', 'icon': Icons.more_horiz_rounded},
];

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isTrip = false;
  int _selectedType = 0;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit(double sw, double sh) {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Room name is required');
      return;
    }
    final isTrip = _isTrip || _selectedType == 0; // TRAVEL type also marks as trip
    Get.find<RoomsController>().createRoom(
      name,
      _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      isTrip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final bool isTablet = sw > 600;

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            child: Column(
              children: [
                _TopBar(sw: sw, sh: sh),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? sw * 0.06 : sw * 0.048,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: sh * 0.016),

                        // Headline
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Create a\n',
                                style: TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: sw * 0.082,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  color: SEColors.textPrimary,
                                  height: 1.06,
                                ),
                              ),
                              TextSpan(
                                text: 'new room.',
                                style: TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: sw * 0.082,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  color: SEColors.accent,
                                  height: 1.06,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: sh * 0.006),
                        Text(
                          'Set up a shared space for your group',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.034,
                            fontWeight: FontWeight.w400,
                            color: SEColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: sh * 0.036),

                        // Room Name
                        _DarkUnderlineField(
                          label: 'Room Name',
                          hint: 'e.g. Goa Trip 2024',
                          controller: _nameCtrl,
                          sw: sw,
                          sh: sh,
                          onChanged: (v) {
                            if (_nameError != null) {
                              setState(() => _nameError = null);
                            }
                          },
                        ),
                        if (_nameError != null) ...[
                          SizedBox(height: sh * 0.007),
                          Text(
                            _nameError!,
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.030,
                              color: SEColors.negative,
                            ),
                          ),
                        ],
                        SizedBox(height: sh * 0.032),

                        // Description
                        _DarkUnderlineField(
                          label: 'Description (optional)',
                          hint: 'What is this room for?',
                          controller: _descCtrl,
                          sw: sw,
                          sh: sh,
                          maxLines: 4,
                          minLines: 3,
                        ),
                        SizedBox(height: sh * 0.036),

                        // Room type label
                        Text(
                          'Room Type',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.028,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: SEColors.textMuted,
                          ),
                        ),
                        SizedBox(height: sh * 0.014),
                        SizedBox(
                          height: sh * 0.114,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _roomTypes.length,
                            separatorBuilder: (_, __) =>
                                SizedBox(width: sw * 0.030),
                            itemBuilder: (_, i) {
                              final t = _roomTypes[i];
                              return SECategoryChip(
                                label: t['label'] as String,
                                icon: t['icon'] as IconData,
                                selected: _selectedType == i,
                                sw: sw,
                                sh: sh,
                                onTap: () => setState(() => _selectedType = i),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: sh * 0.028),

                        // Trip toggle
                        GestureDetector(
                          onTap: () => setState(() => _isTrip = !_isTrip),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(
                              horizontal: sw * 0.042,
                              vertical: sh * 0.018,
                            ),
                            decoration: BoxDecoration(
                              color: SEColors.surfaceDeep,
                              borderRadius: BorderRadius.circular(sw * 0.034),
                              border: Border.all(
                                color: _isTrip
                                    ? SEColors.primary.withValues(alpha: 0.40)
                                    : SEColors.inputBorder,
                                width: _isTrip ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: sw * 0.096,
                                  height: sw * 0.096,
                                  decoration: BoxDecoration(
                                    color: SEColors.primary.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      sw * 0.022,
                                    ),
                                    border: Border.all(
                                      color: SEColors.primary.withValues(
                                        alpha: 0.20,
                                      ),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.flight_rounded,
                                    size: sw * 0.046,
                                    color: SEColors.primaryLight,
                                  ),
                                ),
                                SizedBox(width: sw * 0.032),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'This is a Trip',
                                        style: TextStyle(
                                          fontFamily: 'DM Sans',
                                          fontSize: sw * 0.038,
                                          fontWeight: FontWeight.w600,
                                          color: SEColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: sh * 0.003),
                                      Text(
                                        'Enables trip analytics & PDF export',
                                        style: TextStyle(
                                          fontFamily: 'DM Sans',
                                          fontSize: sw * 0.030,
                                          color: SEColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _isTrip,
                                  onChanged: (v) => setState(() => _isTrip = v),
                                  activeColor: SEColors.primary,
                                  activeTrackColor: SEColors.primary.withValues(
                                    alpha: 0.30,
                                  ),
                                  inactiveThumbColor: SEColors.textMuted,
                                  inactiveTrackColor: SEColors.inputBorder,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: sh * 0.040),

                        Obx(
                          () => SEPrimaryButton(
                            label: 'Create Room',
                            onTap: () => _submit(sw, sh),
                            sw: sw,
                            sh: sh,
                            icon: Icons.group_add_rounded,
                            isLoading: Get.find<RoomsController>()
                                .isCreatingRoom
                                .value,
                            accent: true,
                          ),
                        ),
                        SizedBox(height: sh * 0.040),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final double sw, sh;
  const _TopBar({required this.sw, required this.sh});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.048,
        vertical: sh * 0.016,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: sw * 0.096,
              height: sw * 0.096,
              decoration: BoxDecoration(
                border: Border.all(color: SEColors.greyLight, width: 1.0),
                borderRadius: BorderRadius.circular(sw * 0.024),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: SEColors.textSecondary,
                size: sw * 0.040,
              ),
            ),
          ),
          const Spacer(),
          SplitEaseLogo(sw: sw, showText: true, horizontal: true, light: true),
          const Spacer(),
          SizedBox(width: sw * 0.096),
        ],
      ),
    );
  }
}

/// Underline-style text field adapted for the dark theme
class _DarkUnderlineField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final double sw, sh;
  final int maxLines;
  final int minLines;
  final ValueChanged<String>? onChanged;

  const _DarkUnderlineField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.sw,
    required this.sh,
    this.maxLines = 1,
    this.minLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.024,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: SEColors.textMuted,
          ),
        ),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: minLines,
          onChanged: onChanged,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: sw * 0.044,
            fontWeight: FontWeight.w500,
            color: SEColors.textPrimary,
          ),
          cursorColor: SEColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.044,
              fontWeight: FontWeight.w400,
              color: SEColors.textMuted,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: sh * 0.014),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: SEColors.greyLight, width: 1.0),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: SEColors.inputBorder, width: 1.0),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: SEColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF6C63FF).withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;
    const sp = 28.0;
    for (double x = sp; x < size.width; x += sp) {
      for (double y = sp; y < size.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 1.2, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => false;
}
