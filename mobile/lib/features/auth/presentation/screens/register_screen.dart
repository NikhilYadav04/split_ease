import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/text_field.dart';
import '../controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _agreed = false;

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
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final bool isTablet = sw > 600;
    final ctrl = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: SEColors.background,
      body: Stack(
        children: [
          // ── Background texture ─────────────────────────────────────────────
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

          // ── Glow blob bottom-left ──────────────────────────────────────────
          Positioned(
            bottom: -sh * 0.12,
            left: -sw * 0.20,
            child: Container(
              width: sw * 0.70,
              height: sw * 0.70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SEColors.accent.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Main content ───────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Top nav bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sw * 0.06,
                    vertical: sh * 0.022,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Back / logo
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: sw * 0.10,
                          height: sw * 0.10,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: SEColors.greyLight,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(sw * 0.025),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: SEColors.textSecondary,
                            size: sw * 0.042,
                          ),
                        ),
                      ),
                      SplitEaseLogo(
                        sw: sw,
                        showText: true,
                        horizontal: true,
                        light: true,
                      ),
                      SizedBox(width: sw * 0.10), // balance
                    ],
                  ),
                ),

                // Scrollable form
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? sw * 0.10 : sw * 0.06,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: sh * 0.025),

                          // Step indicator
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: sw * 0.030,
                                  vertical: sh * 0.007,
                                ),
                                decoration: BoxDecoration(
                                  color: SEColors.accent.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    sw * 0.020,
                                  ),
                                  border: Border.all(
                                    color: SEColors.accent.withValues(
                                      alpha: 0.3,
                                    ),
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  'New account',
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.028,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                    color: SEColors.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: sh * 0.020),

                          // Headline
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Start\nsplitting\n',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.082,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.textPrimary,
                                    height: 1.08,
                                  ),
                                ),
                                TextSpan(
                                  text: 'smarter.',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.082,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.accent,
                                    height: 1.08,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: sh * 0.040),

                          // ── Fields ────────────────────────────────────────
                          SETextField(
                            label: 'Full name',
                            hint: 'John Doe',
                            controller: _nameCtrl,
                            sw: sw,
                            sh: sh,
                            isTablet: isTablet,
                            isRequired: true,
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              size: sw * 0.042,
                              color: SEColors.textMuted,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                          ),
                          SizedBox(height: sh * 0.022),

                          SETextField(
                            label: 'Email',
                            hint: 'you@example.com',
                            controller: _emailCtrl,
                            sw: sw,
                            sh: sh,
                            isTablet: isTablet,
                            isRequired: true,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icon(
                              Icons.alternate_email_rounded,
                              size: sw * 0.042,
                              color: SEColors.textMuted,
                            ),
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Enter a valid email'
                                : null,
                          ),
                          SizedBox(height: sh * 0.022),

                          SETextField(
                            label: 'Password',
                            hint: 'Min 6 characters',
                            controller: _passCtrl,
                            sw: sw,
                            sh: sh,
                            isTablet: isTablet,
                            isRequired: true,
                            obscureText: _obscure,
                            prefixIcon: Icon(
                              Icons.lock_outline_rounded,
                              size: sw * 0.042,
                              color: SEColors.textMuted,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: sw * 0.042,
                                color: SEColors.textMuted,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Min 6 characters'
                                : null,
                          ),

                          SizedBox(height: sh * 0.028),

                          // Terms agreement
                          GestureDetector(
                            onTap: () => setState(() => _agreed = !_agreed),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: sw * 0.052,
                                  height: sw * 0.052,
                                  decoration: BoxDecoration(
                                    color: _agreed
                                        ? SEColors.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sw * 0.012,
                                    ),
                                    border: Border.all(
                                      color: _agreed
                                          ? SEColors.primary
                                          : SEColors.greyLight,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _agreed
                                      ? Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: sw * 0.034,
                                        )
                                      : null,
                                ),
                                SizedBox(width: sw * 0.030),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: sw * 0.032,
                                        color: SEColors.textSecondary,
                                        height: 1.5,
                                      ),
                                      children: const [
                                        TextSpan(text: 'I agree to the '),
                                        TextSpan(
                                          text: 'Terms of Service',
                                          style: TextStyle(
                                            color: SEColors.primaryLight,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        TextSpan(text: ' and '),
                                        TextSpan(
                                          text: 'Privacy Policy',
                                          style: TextStyle(
                                            color: SEColors.primaryLight,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: sh * 0.038),

                          // CTA
                          Obx(
                            () => SEPrimaryButton(
                              label: 'Create account',
                              onTap: _submit,
                              sw: sw,
                              sh: sh,
                              isTablet: isTablet,
                              isLoading: ctrl.isLoading.value,
                              accent: true,
                            ),
                          ),

                          SizedBox(height: sh * 0.028),

                          // Sign in link
                          Center(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: sw * 0.034,
                                  color: SEColors.textSecondary,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Already have an account? ',
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.baseline,
                                    baseline: TextBaseline.alphabetic,
                                    child: GestureDetector(
                                      onTap: () => Get.toNamed(AppRoutes.login),
                                      child: Text(
                                        'Sign in',
                                        style: TextStyle(
                                          fontFamily: 'DM Sans',
                                          fontSize: sw * 0.034,
                                          fontWeight: FontWeight.w700,
                                          color: SEColors.primaryLight,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: sh * 0.04),
                        ],
                      ),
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      Get.snackbar(
        '',
        'Please agree to the Terms & Privacy Policy',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: SEColors.surfaceDeep,
        colorText: SEColors.textPrimary,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        messageText: Text(
          'Please agree to the Terms & Privacy Policy',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 14,
            color: SEColors.textPrimary,
          ),
        ),
        titleText: const SizedBox.shrink(),
      );
      return;
    }
    Get.find<AuthController>().register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passCtrl.text,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6C63FF).withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    const spacing = 28.0;
    const radius = 1.2;
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => false;
}
