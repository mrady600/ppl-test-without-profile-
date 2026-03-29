import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import 'auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final ctrl = Get.put(AuthController());

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();

  // Tab: 0 = Sign In, 1 = Register
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Faint barbell bg
          const Positioned.fill(child: _BarbellBg()),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // ── Logo ────────────────────────────────
                  const _Logo(),
                  const SizedBox(height: 40),

                  // ── Tab bar: Sign In / Register ─────────
                  _TabBar(ctrl: _tabCtrl),
                  const SizedBox(height: 28),

                  // ── Form ────────────────────────────────
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Email
                        _InputField(
                          controller: _emailCtrl,
                          hint: 'Email address',
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 12),

                        // Password
                        Obx(() => _InputField(
                              controller: _passwordCtrl,
                              hint: 'Password',
                              icon: Icons.lock_outline_rounded,
                              obscure: ctrl.obscurePassword.value,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  ctrl.obscurePassword.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                  size: 20,
                                ),
                                onPressed: ctrl.togglePassword,
                              ),
                            )),
                        const SizedBox(height: 20),

                        // ── Error message ────────────────
                        Obx(() => ctrl.errorMessage.value.isNotEmpty
                            ? _ErrorBanner(msg: ctrl.errorMessage.value)
                            : const SizedBox.shrink()),

                        // ── Main action button ───────────
                        Obx(() => _MainButton(
                              tabIndex: _tabCtrl.index,
                              isLoading: ctrl.isLoading.value,
                              onTap: () {
                                if (_tabCtrl.index == 0) {
                                  ctrl.signInWithEmail(
                                      _emailCtrl.text, _passwordCtrl.text);
                                } else {
                                  ctrl.registerWithEmail(
                                      _emailCtrl.text, _passwordCtrl.text);
                                }
                              },
                            )),
                        const SizedBox(height: 20),

                        // ── Divider ──────────────────────
                        const _OrDivider(),
                        const SizedBox(height: 20),

                        // ── Google button ────────────────
                        Obx(() => _GoogleButton(
                              isLoading: ctrl.isLoading.value,
                              onTap: ctrl.signInWithGoogle,
                            )),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── Bottom tag ───────────────────────────
                  const Center(
                    child: Text(
                      'Free · Synced · Private',
                      style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF444444),
                          letterSpacing: 1),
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

// ════════════════════════════════════════════════════════
// Logo
// ════════════════════════════════════════════════════════
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _dot(AppColors.pushColor),
            const SizedBox(width: 6),
            _dot(AppColors.pullColor),
            const SizedBox(width: 6),
            _dot(AppColors.legsColor),
          ],
        ),
        const SizedBox(height: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              height: 1,
            ),
            children: [
              TextSpan(
                  text: 'MY ',
                  style: TextStyle(color: Colors.white)),
              TextSpan(
                  text: 'PPL',
                  style: TextStyle(color: AppColors.pushColor)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Track your Push · Pull · Legs workouts',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _dot(Color c) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}

// ════════════════════════════════════════════════════════
// Tab Bar
// ════════════════════════════════════════════════════════
class _TabBar extends StatefulWidget {
  final TabController ctrl;
  const _TabBar({required this.ctrl});

  @override
  State<_TabBar> createState() => _TabBarState();
}

class _TabBarState extends State<_TabBar> {
  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _tab('Sign In', 0),
          _tab('Register', 1),
        ],
      ),
    );
  }

  Widget _tab(String label, int index) {
    final active = widget.ctrl.index == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.ctrl.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.pushColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Input Field
// ════════════════════════════════════════════════════════
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Error Banner
// ════════════════════════════════════════════════════════
class _ErrorBanner extends StatelessWidget {
  final String msg;
  const _ErrorBanner({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pushColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.pushColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.pushColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.pushColor),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Main Action Button (Sign In / Register)
// ════════════════════════════════════════════════════════
class _MainButton extends StatelessWidget {
  final int tabIndex;
  final bool isLoading;
  final VoidCallback onTap;

  const _MainButton({
    required this.tabIndex,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = tabIndex == 0 ? 'SIGN IN' : 'CREATE ACCOUNT';
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: AppColors.pushColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.pushColor.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: isLoading
              ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  ),
                )
              : Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// OR Divider
// ════════════════════════════════════════════════════════
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: Divider(color: Colors.white.withOpacity(0.08), height: 1)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('OR',
              style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF444444),
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600)),
        ),
        Expanded(
            child: Divider(color: Colors.white.withOpacity(0.08), height: 1)),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════
// Google Button
// ════════════════════════════════════════════════════════
class _GoogleButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _GoogleButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Google G logo
              _GoogleIcon(),
              const SizedBox(width: 10),
              const Text(
                'Continue with Google',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()..style = PaintingStyle.fill;

    // Blue (top-left arc)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(Rect.fromLTWH(0, 0, s, s), 3.14 * 1.25, 3.14 * 0.75, true, paint);

    // Red (top-right + right arc)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(Rect.fromLTWH(0, 0, s, s), 3.14 * 1.75, 3.14 * 0.5, true, paint);

    // Yellow (bottom-right arc)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(Rect.fromLTWH(0, 0, s, s), 3.14 * 0.0, 3.14 * 0.75, true, paint);

    // Green (bottom-left arc)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(Rect.fromLTWH(0, 0, s, s), 3.14 * 0.75, 3.14 * 0.5, true, paint);

    // White center circle
    paint.color = Colors.white;
    canvas.drawCircle(Offset(s / 2, s / 2), s * 0.35, paint);

    // Blue right bar (the G cutout)
    paint.color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(s * 0.5, s * 0.38, s * 0.5, s * 0.24),
      paint,
    );
    canvas.drawCircle(Offset(s * 0.5, s / 2), s * 0.24, paint..color = Colors.white);
    paint.color = const Color(0xFF4285F4);
    canvas.drawCircle(Offset(s * 0.5, s / 2), s * 0.16, paint);
    paint.color = Colors.white;
    canvas.drawCircle(Offset(s * 0.5, s / 2), s * 0.35, paint);

    // Re-draw the G shape properly
    paint.color = const Color(0xFF4285F4);
    canvas.drawRect(
        Rect.fromLTWH(s * 0.48, s * 0.42, s * 0.46, s * 0.16), paint);
    canvas.drawArc(
        Rect.fromLTWH(s * 0.1, s * 0.1, s * 0.8, s * 0.8),
        -0.52,
        3.14 * 2,
        false,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.16
          ..color = const Color(0xFF4285F4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ════════════════════════════════════════════════════════
// Barbell background
// ════════════════════════════════════════════════════════
class _BarbellBg extends StatelessWidget {
  const _BarbellBg();

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.035,
      child: CustomPaint(
        painter: _BarbellPainter(),
        size: MediaQuery.of(context).size,
      ),
    );
  }
}

class _BarbellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final cy = size.height * 0.38;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy), width: size.width * 0.75, height: 18),
        const Radius.circular(9),
      ),
      paint,
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(cx + side * size.width * 0.3, cy),
              width: 32,
              height: 80),
          const Radius.circular(7),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(cx + side * size.width * 0.23, cy),
              width: 24,
              height: 64),
          const Radius.circular(5),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}