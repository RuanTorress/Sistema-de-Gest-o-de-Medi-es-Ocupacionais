// lib/app/modules/admin/pages/admin_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFF37474F);
  static const Color hdrEnd = Color(0xFF607D8B);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFF455A64);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

// ═══ Admin item model ═══
class _AdminItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final String route;
  final Color color;
  final Color colorLight;
  final String count;

  const _AdminItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.route,
    required this.color,
    required this.colorLight,
    required this.count,
  });
}

const _adminItems = <_AdminItem>[
  _AdminItem(
    icon: Icons.people_rounded,
    label: 'Usuários',
    subtitle: 'Gerenciar contas e permissões',
    route: '/admin/usuarios/',
    color: Color(0xFF1565C0),
    colorLight: Color(0xFFE3F2FD),
    count: '12',
  ),
  _AdminItem(
    icon: Icons.business_rounded,
    label: 'Empresas',
    subtitle: 'Cadastro e gestão de empresas',
    route: '/empresas/',
    color: Color(0xFF00897B),
    colorLight: Color(0xFFE0F2F1),
    count: '8',
  ),
  _AdminItem(
    icon: Icons.precision_manufacturing_rounded,
    label: 'Equipamentos',
    subtitle: 'Cadastro e calibrações',
    route: '/equipamentos/',
    color: Color(0xFF00A859),
    colorLight: Color(0xFFE8F5E9),
    count: '24',
  ),
  _AdminItem(
    icon: Icons.assignment_rounded,
    label: 'Medições',
    subtitle: 'Registros de medições',
    route: '/medicoes/',
    color: Color(0xFFF57C00),
    colorLight: Color(0xFFFFF3E0),
    count: '156',
  ),
  _AdminItem(
    icon: Icons.groups_rounded,
    label: 'Funcionários',
    subtitle: 'Funcionários por empresa',
    route: '/empresas/',
    color: Color(0xFF283593),
    colorLight: Color(0xFFE8EAF6),
    count: '64',
  ),
  _AdminItem(
    icon: Icons.local_hospital_rounded,
    label: 'Médicos',
    subtitle: 'Corpo clínico e especialidades',
    route: '/medicos/',
    color: Color(0xFF00796B),
    colorLight: Color(0xFFE0F2F1),
    count: '5',
  ),
];

// ═══ Page ═══
class AdminPage extends StatelessWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _DT.bg,
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: _buildQuickStats(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _DT.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('Gerenciamento',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade800,
                            letterSpacing: -.3)),
                    const Spacer(),
                    Text('${_adminItems.length} módulos',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500)),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _AdminCard(item: _adminItems[i]),
                    childCount: _adminItems.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildRecentActivity(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  // ═══ Header ═══
  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_DT.hdrStart, _DT.hdrEnd],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(children: [
            Row(children: [
              _hdrBtn(Icons.arrow_back_ios_new_rounded, () {
                Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Modular.to.pushReplacementNamed('/home/');
              }),
              const Spacer(),
              _hdrBtn(Icons.settings_rounded, () {}),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.admin_panel_settings_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Administração',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Painel de controle do sistema',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _hdrBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: Colors.white, size: 20)),
        ),
      );

  // ═══ Quick Stats ═══
  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_DT.cardR),
        boxShadow: [_DT.cardShadow],
      ),
      child: Row(children: [
        _statItem(Icons.people_rounded, '12', 'Usuários',
            const Color(0xFF1565C0), const Color(0xFFE3F2FD)),
        _statDivider(),
        _statItem(Icons.business_rounded, '8', 'Empresas',
            const Color(0xFF00897B), const Color(0xFFE0F2F1)),
        _statDivider(),
        _statItem(Icons.groups_rounded, '64', 'Funcionários',
            const Color(0xFF283593), const Color(0xFFE8EAF6)),
        _statDivider(),
        _statItem(Icons.local_hospital_rounded, '5', 'Médicos',
            const Color(0xFF00796B), const Color(0xFFE0F2F1)),
      ]),
    );
  }

  Widget _statItem(
          IconData icon, String val, String label, Color color, Color bg) =>
      Expanded(
        child: Column(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 6),
          Text(val,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey.shade800)),
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500)),
        ]),
      );

  Widget _statDivider() => Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.grey.shade100);

  // ═══ Recent Activity ═══
  Widget _buildRecentActivity() {
    final activities = [
      _Activity('Novo usuário cadastrado', 'Carlos Silva', '2h atrás',
          Icons.person_add_rounded, const Color(0xFF1565C0)),
      _Activity('Equipamento calibrado', 'Dosímetro DOS-500', '5h atrás',
          Icons.build_rounded, const Color(0xFF00A859)),
      _Activity('Medição finalizada', 'Empresa ABC Ltda', '1 dia',
          Icons.check_circle_rounded, const Color(0xFFF57C00)),
      _Activity('Médico vinculado', 'Dr. Marcos Oliveira', '2 dias',
          Icons.local_hospital_rounded, const Color(0xFF00796B)),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_DT.cardR),
        boxShadow: [_DT.cardShadow],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.history_rounded, color: Colors.grey.shade600, size: 20),
          const SizedBox(width: 8),
          Text('Atividade recente',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade800)),
        ]),
        const SizedBox(height: 12),
        ...activities.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(a.icon, color: a.color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800)),
                        Text(a.subtitle,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500)),
                      ]),
                ),
                Text(a.time,
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade400)),
              ]),
            )),
      ]),
    );
  }
}

class _Activity {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;
  const _Activity(this.title, this.subtitle, this.time, this.icon, this.color);
}

// ═══ Admin Card ═══
class _AdminCard extends StatefulWidget {
  final _AdminItem item;
  const _AdminCard({required this.item});
  @override
  State<_AdminCard> createState() => _AdminCardState();
}

class _AdminCardState extends State<_AdminCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () => Modular.to.pushNamed(it.route),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.96 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_DT.cardR),
            boxShadow: [_DT.cardShadow],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_DT.cardR),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Modular.to.pushNamed(it.route),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: it.colorLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(it.icon, color: it.color, size: 22),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: it.colorLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(it.count,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: it.color)),
                        ),
                      ]),
                      const Spacer(),
                      Text(it.label,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade800,
                              letterSpacing: -.3)),
                      const SizedBox(height: 3),
                      Text(it.subtitle,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w400),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
