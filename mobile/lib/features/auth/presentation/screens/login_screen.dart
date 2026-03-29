import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared/widgets/logo.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/text_field.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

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
          // ── Background texture dots ────────────────────────────────────────
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

          // ── Subtle glow blob top-right ─────────────────────────────────────
          Positioned(
            top: -sh * 0.10,
            right: -sw * 0.25,
            child: Container(
              width: sw * 0.75,
              height: sw * 0.75,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SEColors.primary.withValues(alpha: 0.18),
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
                // Top bar — logo left, register link right
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sw * 0.06,
                    vertical: sh * 0.022,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SplitEaseLogo(
                        sw: sw,
                        showText: true,
                        horizontal: true,
                        light: true,
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.register),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: sw * 0.040,
                            vertical: sh * 0.010,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: SEColors.greyLight,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(sw * 0.020),
                          ),
                          child: Text(
                            'Sign up',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.032,
                              fontWeight: FontWeight.w500,
                              color: SEColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable form body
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
                          SizedBox(height: sh * 0.04),

                          // Headline
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Welcome\n',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.088,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.textPrimary,
                                    height: 1.05,
                                  ),
                                ),
                                TextSpan(
                                  text: 'back.',
                                  style: TextStyle(
                                    fontFamily: 'Playfair Display',
                                    fontSize: sw * 0.088,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.italic,
                                    color: SEColors.primary,
                                    height: 1.05,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: sh * 0.010),
                          Text(
                            'Sign in to continue splitting with your people.',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: sw * 0.036,
                              fontWeight: FontWeight.w400,
                              color: SEColors.textSecondary,
                              height: 1.5,
                            ),
                          ),

                          SizedBox(height: sh * 0.048),

                          // ── Fields ────────────────────────────────────────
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
                            hint: '••••••••',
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

                          // Forgot password
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: EdgeInsets.only(top: sh * 0.012),
                              child: GestureDetector(
                                onTap: () {}, // TODO: forgot password route
                                child: Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: sw * 0.032,
                                    fontWeight: FontWeight.w500,
                                    color: SEColors.primaryLight,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: sh * 0.040),

                          // CTA button
                          Obx(
                            () => SEPrimaryButton(
                              label: 'Sign in',
                              onTap: _submit,
                              sw: sw,
                              sh: sh,
                              isTablet: isTablet,
                              isLoading: ctrl.isLoading.value,
                              accent: true,
                            ),
                          ),

                          SizedBox(height: sh * 0.030),

                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: SEColors.divider,
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: sw * 0.030,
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
                                  color: SEColors.divider,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: sh * 0.025),

                          // Sign up link as secondary button
                          SEPrimaryButton(
                            label: 'Create an account',
                            onTap: () => Get.toNamed(AppRoutes.register),
                            sw: sw,
                            sh: sh,
                            isTablet: isTablet,
                            outlined: true,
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
    Get.find<AuthController>().login(_emailCtrl.text.trim(), _passCtrl.text);
  }
}

// Subtle dot-grid background texture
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
