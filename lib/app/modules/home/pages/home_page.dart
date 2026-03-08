import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../../../theme/app_theme.dart';
import '../../auth/stores/auth_store.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Design tokens
// ═══════════════════════════════════════════════════════════════════════════════

class _C {
  static const Color headerStart = Color(0xFF00A859);
  static const Color headerEnd = Color(0xFF00C96D);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color cardBg = Colors.white;
  static const double cardR = 18;
  static const double iconR = 16;

  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 16,
    offset: const Offset(0, 6),
  );
  static BoxShadow subtleShadow = BoxShadow(
    color: Colors.black.withOpacity(.03),
    blurRadius: 8,
    offset: const Offset(0, 3),
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// Feature data
// ═══════════════════════════════════════════════════════════════════════════════

class _Feature {
  final IconData icon;
  final String label;
  final String subtitle;
  final String route;
  final Color color;
  final Color colorLight;

  const _Feature({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.route,
    required this.color,
    required this.colorLight,
  });
}

const _features = <_Feature>[
  _Feature(
    icon: Icons.business_rounded,
    label: 'Empresas',
    subtitle: 'Cadastro e gestão',
    route: '/empresas/',
    color: Color(0xFF1565C0),
    colorLight: Color(0xFFE3F2FD),
  ),
  _Feature(
    icon: Icons.groups_rounded,
    label: 'Funcionários',
    subtitle: 'Colaboradores e setores',
    route: '/funcionarios/',
    color: Color(0xFF283593),
    colorLight: Color(0xFFE8EAF6),
  ),
  _Feature(
    icon: Icons.local_hospital_rounded,
    label: 'Médicos',
    subtitle: 'Corpo clínico ocupacional',
    route: '/medicos/',
    color: Color(0xFF00796B),
    colorLight: Color(0xFFE0F2F1),
  ),
  _Feature(
    icon: Icons.precision_manufacturing_rounded,
    label: 'Equipamentos',
    subtitle: 'Calibrações e controle',
    route: '/equipamentos/',
    color: Color(0xFF00A859),
    colorLight: Color(0xFFE8F5E9),
  ),
  _Feature(
    icon: Icons.hearing_rounded,
    label: 'Medição de Ruído',
    subtitle: 'Registros e análises',
    route: '/ruido/',
    color: Color(0xFFF57C00),
    colorLight: Color(0xFFFFF3E0),
  ),
  _Feature(
    icon: Icons.science_rounded,
    label: 'Medição Química',
    subtitle: 'Agentes e exposições',
    route: '/quimica/',
    color: Color(0xFF7B1FA2),
    colorLight: Color(0xFFF3E5F5),
  ),
  _Feature(
    icon: Icons.thermostat_rounded,
    label: 'Medição de Calor',
    subtitle: 'IBUTG e conforto',
    route: '/medicoes/',
    color: Color(0xFFD32F2F),
    colorLight: Color(0xFFFFEBEE),
  ),
  _Feature(
    icon: Icons.admin_panel_settings_rounded,
    label: 'Administração',
    subtitle: 'Configurações e acessos',
    route: '/admin/',
    color: Color(0xFF455A64),
    colorLight: Color(0xFFECEFF1),
  ),
];

// ═══════════════════════════════════════════════════════════════════════════════
// Page
// ═══════════════════════════════════════════════════════════════════════════════

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  void _logout(BuildContext context) {
    final store = Modular.get<AuthStore>();
    store.user = null;
    store.token = null;
    Modular.to.pushReplacementNamed('/login/');
  }

  @override
  Widget build(BuildContext context) {
    final auth = Modular.get<AuthStore>();
    final rawName = _extractUserName(auth.user);
    final firstName = _firstName(rawName);
    final mq = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _C.bg,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ───── Header ─────
            SliverToBoxAdapter(
              child: _buildHeader(context, rawName, firstName),
            ),

            // ───── Quick stats ─────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: _buildQuickStats(context),
              ),
            ),

            // ───── Section title ─────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Módulos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                        letterSpacing: -.3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_features.length} disponíveis',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            // ───── Feature cards ─────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FeatureCard(feature: _features[i]),
                  ),
                  childCount: _features.length,
                ),
              ),
            ),

            // ───── Bottom spacing ─────
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  // ═══ Header ═══
  Widget _buildHeader(BuildContext context, String userName, String firstName) {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetIcon;
    if (hour < 12) {
      greeting = 'Bom dia';
      greetIcon = Icons.wb_sunny_rounded;
    } else if (hour < 18) {
      greeting = 'Boa tarde';
      greetIcon = Icons.wb_cloudy_rounded;
    } else {
      greeting = 'Boa noite';
      greetIcon = Icons.nightlight_round;
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.headerStart, _C.headerEnd],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            children: [
              // Top bar: logo + logout
              Row(
                children: [
                  // Logo badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(.25)),
                    ),
                    child: const Text(
                      'RTorres',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: -.3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Notification hint
                  _headerBtn(Icons.notifications_none_rounded, () {}),
                  const SizedBox(width: 8),
                  _headerBtn(Icons.logout_rounded, () => _logout(context),
                      tooltip: 'Sair'),
                ],
              ),
              const SizedBox(height: 24),

              // Greeting
              Row(
                children: [
                  // Avatar
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(.4), width: 2),
                    ),
                    child: Center(
                      child: Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(greetIcon,
                                color: Colors.white.withOpacity(.9), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              '$greeting,',
                              style: TextStyle(
                                color: Colors.white.withOpacity(.85),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          firstName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Gerencie seus laboratórios e medições',
                          style: TextStyle(
                            color: Colors.white.withOpacity(.75),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerBtn(IconData icon, VoidCallback onTap, {String? tooltip}) {
    final w = Material(
      color: Colors.white.withOpacity(.15),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip, child: w) : w;
  }

  // ═══ Quick Stats ═══
  Widget _buildQuickStats(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.cardBg,
        borderRadius: BorderRadius.circular(_C.cardR),
        boxShadow: [_C.cardShadow],
      ),
      child: Row(
        children: [
          _statItem(
            Icons.business_rounded,
            'Empresas',
            const Color(0xFF1565C0),
            const Color(0xFFE3F2FD),
          ),
          _statDivider(),
          _statItem(
            Icons.precision_manufacturing_rounded,
            'Equipam.',
            const Color(0xFF00A859),
            const Color(0xFFE8F5E9),
          ),
          _statDivider(),
          _statItem(
            Icons.assignment_rounded,
            'Medições',
            const Color(0xFFF57C00),
            const Color(0xFFFFF3E0),
          ),
          _statDivider(),
          _statItem(
            Icons.verified_rounded,
            'Calibrações',
            const Color(0xFF7B1FA2),
            const Color(0xFFF3E5F5),
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String label, Color color, Color bg) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _statDivider() => Container(
        width: 1,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: Colors.grey.shade100,
      );

  // ═══ Helpers ═══
  static String _extractUserName(dynamic user) {
    if (user == null) return 'Usuário';
    try {
      final nome = (user.nome ?? user.name ?? '').toString().trim();
      if (nome.isNotEmpty) return nome;
      final email = (user.email ?? '').toString().trim();
      if (email.isNotEmpty) return email;
    } catch (_) {
      if (user is Map) {
        final nome = (user['nome'] ?? user['name'] ?? '').toString().trim();
        if (nome.isNotEmpty) return nome;
        final email = (user['email'] ?? '').toString().trim();
        if (email.isNotEmpty) return email;
      }
    }
    return 'Usuário';
  }

  static String _firstName(String full) {
    final parts = full.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : full;
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Feature Card
// ═══════════════════════════════════════════════════════════════════════════════

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  const _FeatureCard({required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () => Modular.to.pushNamed(f.route),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: _C.cardBg,
            borderRadius: BorderRadius.circular(_C.cardR),
            boxShadow: [_C.subtleShadow],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_C.cardR),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Modular.to.pushNamed(f.route),
              borderRadius: BorderRadius.circular(_C.cardR),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Row(
                  children: [
                    // Icon com gradiente
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: f.colorLight,
                        borderRadius: BorderRadius.circular(_C.iconR),
                      ),
                      child: Icon(f.icon, color: f.color, size: 26),
                    ),
                    const SizedBox(width: 16),

                    // Textos
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade900,
                              letterSpacing: -.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            f.subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Seta
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: f.colorLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: f.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
