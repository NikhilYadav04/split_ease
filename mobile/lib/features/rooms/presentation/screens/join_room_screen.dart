import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../controllers/rooms_controller.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _codeCtrl = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _codeCtrl.addListener(() {
      if (_error != null) setState(() => _error = null);
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _openScanner(double sw, double sh) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QrScanSheet(
        sw: sw,
        sh: sh,
        onScanned: (code) {
          _codeCtrl.text = code;
          _join();
        },
      ),
    );
  }

  void _join() {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() => _error = 'Code must be exactly 6 characters');
      return;
    }
    setState(() => _error = null);
    Get.find<RoomsController>().joinRoom(code);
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
                                text: 'Join a\n',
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
                                text: 'existing room.',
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
                          'Ask your group admin for the 6-character invite code.',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: sw * 0.034,
                            fontWeight: FontWeight.w400,
                            color: SEColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: sh * 0.036),

                        // Code field using underline style like CreateRoom
                        _DarkUnderlineField(
                          label: 'Invite Code',
                          hint: '· · · · · ·',
                          controller: _codeCtrl,
                          sw: sw,
                          sh: sh,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          isCode: true,
                          onChanged: (v) {
                            if (_error != null) {
                              setState(() => _error = null);
                            }
                          },
                          onSubmitted: (_) => _join(),
                        ),

                        if (_error != null) ...[
                          SizedBox(height: sh * 0.010),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: sw * 0.034,
                                color: SEColors.negative,
                              ),
                              SizedBox(width: sw * 0.014),
                              Text(
                                _error!,
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: sw * 0.030,
                                  color: SEColors.negative,
                                ),
                              ),
                            ],
                          ),
                        ],

                        SizedBox(height: sh * 0.040),

                        Obx(
                          () => SEPrimaryButton(
                            label: 'Join Room',
                            icon: Icons.login_rounded,
                            onTap: _join,
                            sw: sw,
                            sh: sh,
                            isLoading: Get.find<RoomsController>()
                                .isJoiningRoom
                                .value,
                          ),
                        ),

                        SizedBox(height: sh * 0.016),

                        // Scan QR button
                        GestureDetector(
                          onTap: () => _openScanner(sw, sh),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: sh * 0.020),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: SEColors.primary.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(sw * 0.036),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.qr_code_scanner_rounded,
                                  color: SEColors.primaryLight,
                                  size: sw * 0.048,
                                ),
                                SizedBox(width: sw * 0.024),
                                Text(
                                  'Scan QR Code',
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.038,
                                    fontWeight: FontWeight.w600,
                                    color: SEColors.primaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: sh * 0.028),

                        // Divider
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: SEColors.divider.withValues(alpha: 0.5),
                                height: 1,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: sw * 0.028,
                              ),
                              child: Text(
                                'or',
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: sw * 0.030,
                                  color: SEColors.textMuted,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: SEColors.divider.withValues(alpha: 0.5),
                                height: 1,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: sh * 0.022),

                        Center(
                          child: GestureDetector(
                            onTap: () => Get.toNamed(AppRoutes.createRoom),
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: sw * 0.034,
                                  color: SEColors.textSecondary,
                                ),
                                children: [
                                  const TextSpan(text: "Don't have a code? "),
                                  TextSpan(
                                    text: 'Create a new room',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: SEColors.primaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

/// Underline-style text field — shared with CreateRoomScreen
class _DarkUnderlineField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final double sw, sh;
  final int maxLines;
  final int minLines;
  final int? maxLength;
  final bool isCode;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const _DarkUnderlineField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.sw,
    required this.sh,
    this.maxLines = 1,
    this.minLines = 1,
    this.maxLength,
    this.isCode = false,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.onSubmitted,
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
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          textAlign: textAlign,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: isCode ? sw * 0.058 : sw * 0.044,
            fontWeight: FontWeight.w700,
            letterSpacing: isCode ? sw * 0.018 : 0,
            color: isCode ? SEColors.primaryLight : SEColors.textPrimary,
          ),
          cursorColor: SEColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: isCode ? sw * 0.048 : sw * 0.044,
              fontWeight: FontWeight.w400,
              letterSpacing: isCode ? sw * 0.014 : 0,
              color: SEColors.textMuted,
            ),
            counterText: '',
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

class _QrScanSheet extends StatefulWidget {
  final double sw, sh;
  final ValueChanged<String> onScanned;
  const _QrScanSheet({required this.sw, required this.sh, required this.onScanned});

  @override
  State<_QrScanSheet> createState() => _QrScanSheetState();
}

class _QrScanSheetState extends State<_QrScanSheet> {
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final raw = capture.barcodes.firstOrNull?.rawValue ?? '';
    final code = raw.trim().toUpperCase();
    if (code.length != 6 || !RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) return;
    _handled = true;
    Navigator.pop(context);
    widget.onScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    final sw = widget.sw;
    final sh = widget.sh;

    return Container(
      height: sh * 0.72,
      decoration: BoxDecoration(
        color: SEColors.surfaceDeep,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          SizedBox(height: sh * 0.014),
          Container(
            width: sw * 0.1,
            height: 4,
            decoration: BoxDecoration(
              color: SEColors.inputBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: sh * 0.022),
          Text(
            'Scan Room QR Code',
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontStyle: FontStyle.italic,
              fontSize: sw * 0.052,
              fontWeight: FontWeight.w700,
              color: SEColors.textPrimary,
            ),
          ),
          SizedBox(height: sh * 0.006),
          Text(
            'Point your camera at the QR code in the room',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: sw * 0.032,
              color: SEColors.textMuted,
            ),
          ),
          SizedBox(height: sh * 0.024),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(onDetect: _onDetect),
                  CustomPaint(painter: _ScanOverlay()),
                ],
              ),
            ),
          ),
          SizedBox(height: sh * 0.028),
        ],
      ),
    );
  }
}

class _ScanOverlay extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = Colors.black54;
    final clear = Paint()..blendMode = BlendMode.clear;
    final frame = Paint()
      ..color = SEColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final boxSize = size.width * 0.65;
    final left = (size.width - boxSize) / 2;
    final top = (size.height - boxSize) / 2;
    final rect = Rect.fromLTWH(left, top, boxSize, boxSize);
    const r = 12.0;
    const arm = 28.0;

    // Dim entire canvas, punch out the scan box
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(Offset.zero & size, dim);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(r)), clear);
    canvas.restore();

    // Corner accents (lime brackets)
    final corners = <(Offset, Offset, Offset)>[
      (rect.topLeft,     const Offset(arm, 0),  const Offset(0, arm)),
      (rect.topRight,    const Offset(-arm, 0), const Offset(0, arm)),
      (rect.bottomLeft,  const Offset(arm, 0),  const Offset(0, -arm)),
      (rect.bottomRight, const Offset(-arm, 0), const Offset(0, -arm)),
    ];
    for (final (origin, h, v) in corners) {
      canvas.drawLine(origin, origin + h, frame);
      canvas.drawLine(origin, origin + v, frame);
    }
  }

  @override
  bool shouldRepaint(_ScanOverlay old) => false;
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
