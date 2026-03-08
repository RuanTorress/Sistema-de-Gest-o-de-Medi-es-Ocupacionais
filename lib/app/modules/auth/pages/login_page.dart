// lib/app/modules/auth/pages/login_page.dart
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mobx/mobx.dart' show reaction, ReactionDisposer;
import '../../../theme/app_theme.dart';
import '../stores/auth_store.dart';

/// Imagens
const kLoginSideImage = 'assets/images/higiene.jpeg';
const kLogoImage = 'assets/images/logo.png';

// ═══════════════════════════════════════════════════════════════════════════════
// Design Tokens
// ═══════════════════════════════════════════════════════════════════════════════

class _C {
  static const Color primary = Color(0xFF00A859);
  static const Color primaryDark = Color(0xFF00894A);
  static const Color gradStart = Color(0xFF00A859);
  static const Color gradEnd = Color(0xFF00C96D);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color cardBg = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color inputBg = Color(0xFFF9FAFB);
  static const Color inputBorder = Color(0xFFE5E7EB);
  static const Color inputFocusBorder = Color(0xFF00A859);
  static const double cardR = 24;
  static const double inputR = 14;

  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.08),
    blurRadius: 32,
    offset: const Offset(0, 12),
  );
  static BoxShadow buttonShadow = BoxShadow(
    color: const Color(0xFF00A859).withOpacity(.3),
    blurRadius: 16,
    offset: const Offset(0, 6),
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// Page
// ═══════════════════════════════════════════════════════════════════════════════

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passFocus = FocusNode();
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fadeLogo;
  late final Animation<double> _fadeCard;
  late final Animation<Offset> _slideCard;

  late final AnimationController _pulseAnim;
  late final Animation<double> _pulse;

  late final ReactionDisposer _idReaction;

  AuthStore get store => Modular.get<AuthStore>();

  @override
  void initState() {
    super.initState();

    // Main entrance animation
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeLogo = CurvedAnimation(
        parent: _anim, curve: const Interval(0, 0.5, curve: Curves.easeOut));
    _fadeCard = CurvedAnimation(
        parent: _anim, curve: const Interval(0.2, 1, curve: Curves.easeOut));
    _slideCard = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _anim,
            curve: const Interval(0.2, 1, curve: Curves.easeOutCubic)));

    // Subtle pulse for decorative elements
    _pulseAnim =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseAnim, curve: Curves.easeInOut));

    // Preenche se já houver prefs
    _idCtrl.text = store.identifier;
    _passCtrl.text = store.password;

    _idReaction = reaction<String>(
      (_) => store.identifier,
      (value) {
        if (_idCtrl.text != value) {
          _idCtrl.text = value;
          _idCtrl.selection = TextSelection.collapsed(offset: value.length);
        }
      },
    );

    _anim.forward();
  }

  @override
  void dispose() {
    _idReaction();
    _anim.dispose();
    _pulseAnim.dispose();
    _idCtrl.dispose();
    _passCtrl.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await store.login(_idCtrl.text.trim(), _passCtrl.text);
    if (ok) Modular.to.pushReplacementNamed('/home/');
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width >= 900;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            // ── Background gradient ──
            Positioned.fill(child: _GradientBackground(pulse: _pulse)),

            // ── Content ──
            SafeArea(
              child: Center(
                child: isWide ? _buildWideLayout(mq) : _buildMobileLayout(mq),
              ),
            ),

            // ── Footer ──
            Positioned(
              left: 0,
              right: 0,
              bottom: mq.padding.bottom + 8,
              child: Center(
                child: Text(
                  '© ${DateTime.now().year} RTorres — Higiene Ocupacional',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(.5),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Wide (Desktop) layout
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildWideLayout(MediaQueryData mq) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1100),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Row(
          children: [
            // Left: Image panel
            Expanded(
              flex: 5,
              child: FadeTransition(
                opacity: _fadeLogo,
                child: _buildImagePanel(),
              ),
            ),
            const SizedBox(width: 40),
            // Right: Login form
            Expanded(
              flex: 4,
              child: SlideTransition(
                position: _slideCard,
                child: FadeTransition(
                  opacity: _fadeCard,
                  child: _buildLoginCard(mq),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Mobile layout
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildMobileLayout(MediaQueryData mq) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + mq.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Logo area
            FadeTransition(
              opacity: _fadeLogo,
              child: _buildMobileBrand(),
            ),
            const SizedBox(height: 32),
            // Login card
            SlideTransition(
              position: _slideCard,
              child: FadeTransition(
                opacity: _fadeCard,
                child: _buildLoginCard(mq),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Image Panel (wide layout)
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildImagePanel() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 560),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.2),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.asset(
              kLoginSideImage,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => Container(
                color: _C.primaryDark,
                child: const Icon(Icons.image_not_supported_outlined,
                    size: 64, color: Colors.white38),
              ),
            ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(.1),
                    Colors.black.withOpacity(.65),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
            // Content overlay
            Positioned(
              left: 28,
              right: 28,
              bottom: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(.2)),
                    ),
                    child: Image.asset(
                      kLogoImage,
                      width: 36,
                      height: 36,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.eco_rounded,
                          color: Colors.white,
                          size: 28),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tiltyn do sistema',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Higiene Ocupacional',
                    style: TextStyle(
                      color: Colors.white.withOpacity(.8),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Feature pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _featurePill(Icons.hearing_rounded, 'Ruído'),
                      _featurePill(Icons.science_rounded, 'Química'),
                      _featurePill(Icons.thermostat_rounded, 'Calor'),
                      _featurePill(Icons.groups_rounded, 'Equipe'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featurePill(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(.2)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: Colors.white.withOpacity(.9)),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(.9),
                  fontWeight: FontWeight.w500)),
        ]),
      );

  // ═══════════════════════════════════════════════════════════════════════════
  // Mobile Brand
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildMobileBrand() {
    return Column(children: [
      // Logo icon
      Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(.2), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            kLogoImage,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.eco_rounded, color: Colors.white, size: 36),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text(
        'Rtorres',
        style: TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Higiene Ocupacional',
        style: TextStyle(
          color: Colors.white.withOpacity(.7),
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: .5,
        ),
      ),
    ]);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Login Card
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildLoginCard(MediaQueryData mq) {
    return Observer(
      builder: (_) => Container(
        constraints: const BoxConstraints(maxWidth: 440),
        decoration: BoxDecoration(
          color: _C.cardBg,
          borderRadius: BorderRadius.circular(_C.cardR),
          boxShadow: [_C.cardShadow],
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title
                Text(
                  'Bem-vindo de volta',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _C.textPrimary,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Faça login para acessar o sistema',
                  style: TextStyle(
                    fontSize: 14,
                    color: _C.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 28),

                // ── E-mail field ──
                _buildLabel('E-mail ou CPF'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _idCtrl,
                  decoration: _inputDecoration(
                    hint: 'seu@email.com',
                    prefixIcon: Icons.mail_outline_rounded,
                  ),
                  autofillHints: const [
                    AutofillHints.username,
                    AutofillHints.email,
                  ],
                  textInputAction: TextInputAction.next,
                  onChanged: (v) => store.identifier = v,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe seu usuário ou e-mail'
                      : null,
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_passFocus),
                ),
                const SizedBox(height: 20),

                // ── Password field ──
                _buildLabel('Senha'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passCtrl,
                  focusNode: _passFocus,
                  decoration: _inputDecoration(
                    hint: '••••••••',
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _C.textSecondary,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => store.password = v,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Informe sua senha' : null,
                ),
                const SizedBox(height: 16),

                // ── Remember / Forgot ──
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: Checkbox(
                            value: store.rememberMe,
                            onChanged: (v) => store.setRememberMe(v ?? false),
                            activeColor: _C.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            side: BorderSide(color: _C.inputBorder, width: 1.5),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Lembrar de mim',
                            style: TextStyle(
                                fontSize: 13,
                                color: _C.textSecondary,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        // futura recuperação de senha
                      },
                      child: Text('Esqueceu a senha?',
                          style: TextStyle(
                              fontSize: 13,
                              color: _C.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Login button ──
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: store.loading ? [] : [_C.buttonShadow],
                    gradient: store.loading
                        ? null
                        : const LinearGradient(
                            colors: [_C.gradStart, _C.gradEnd]),
                    color: store.loading ? Colors.grey.shade300 : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: store.loading ? null : _submit,
                      child: Center(
                        child: store.loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5, color: Colors.white))
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Entrar',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: .3)),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded,
                                      color: Colors.white, size: 20),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),

                // ── Error message ──
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: (store.errorMessage != null &&
                          store.errorMessage!.isNotEmpty)
                      ? Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: Color(0xFFDC2626), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(store.errorMessage!,
                                    style: const TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500)),
                              ),
                            ]),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 20),

                // ── Divider ──
                Row(children: [
                  Expanded(child: Divider(color: Colors.grey.shade200)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('ou',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.w500)),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade200)),
                ]),

                const SizedBox(height: 16),

                // ── Secondary actions ──
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    Text('Precisa de acesso?',
                        style:
                            TextStyle(fontSize: 13, color: _C.textSecondary)),
                    GestureDetector(
                      onTap: () {},
                      child: Text('Fale com o administrador',
                          style: TextStyle(
                              fontSize: 13,
                              color: _C.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══ Helpers ═══

  Widget _buildLabel(String text) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _C.textPrimary,
        ),
      );

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: _C.textSecondary, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _C.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_C.inputR),
        borderSide: BorderSide(color: _C.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_C.inputR),
        borderSide: BorderSide(color: _C.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_C.inputR),
        borderSide: BorderSide(color: _C.inputFocusBorder, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_C.inputR),
        borderSide: const BorderSide(color: Color(0xFFFCA5A5)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_C.inputR),
        borderSide: const BorderSide(color: Color(0xFFF87171), width: 1.5),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Gradient Background with animated decorative elements
// ═══════════════════════════════════════════════════════════════════════════════

class _GradientBackground extends StatelessWidget {
  final Animation<double> pulse;
  const _GradientBackground({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (ctx, _) => CustomPaint(
        painter: _BgPainter(pulse.value),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0D1B2A),
                Color(0xFF1B2838),
                Color(0xFF0D2818),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final double pulse;
  _BgPainter(this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    // Top-left green glow
    paint.color = const Color(0xFF00A859).withOpacity(.08 * pulse);
    canvas.drawCircle(
        Offset(size.width * .1, size.height * .15), 180 * pulse, paint);

    // Center-right teal glow
    paint.color = const Color(0xFF00C96D).withOpacity(.05 * pulse);
    canvas.drawCircle(Offset(size.width * .85, size.height * .4), 140, paint);

    // Bottom-left subtle glow
    paint.color = const Color(0xFF00A859).withOpacity(.04 * pulse);
    canvas.drawCircle(Offset(size.width * .3, size.height * .85), 120, paint);

    // Grid pattern (subtle)
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(.015)
      ..strokeWidth = 0.5;
    const gridSize = 60.0;
    for (var x = 0.0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) => old.pulse != pulse;
}
