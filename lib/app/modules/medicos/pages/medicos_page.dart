// lib/app/modules/medicos/pages/medicos_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFF00796B);
  static const Color hdrEnd = Color(0xFF26A69A);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFF00796B);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

// ═══ Mock data ═══
class _MockMedico {
  final String nome;
  final String crm;
  final String especialidade;
  final String telefone;
  final String email;
  final String empresas;
  final String status;
  final String horarioAtendimento;
  final String endereco;
  final String formacao;
  final List<String> certificacoes;

  const _MockMedico({
    required this.nome,
    required this.crm,
    required this.especialidade,
    required this.telefone,
    required this.email,
    required this.empresas,
    required this.status,
    required this.horarioAtendimento,
    required this.endereco,
    required this.formacao,
    required this.certificacoes,
  });
}

const _mockData = <_MockMedico>[
  _MockMedico(
    nome: 'Dr. Marcos Oliveira',
    crm: 'CRM/SP 123456',
    especialidade: 'Medicina do Trabalho',
    telefone: '(11) 99876-5432',
    email: 'marcos.oliveira@clinica.com.br',
    empresas: 'Indústria Química Nacional, Metalúrgica São Paulo',
    status: 'ATIVO',
    horarioAtendimento: 'Seg–Sex 08:00–17:00',
    endereco: 'Rua das Clínicas, 450 — São Paulo/SP',
    formacao: 'USP — Faculdade de Medicina (2008)',
    certificacoes: [
      'RQE Medicina do Trabalho',
      'ANAMT',
      'Audiometria Ocupacional'
    ],
  ),
  _MockMedico(
    nome: 'Dra. Fernanda Reis',
    crm: 'CRM/SP 654321',
    especialidade: 'Medicina do Trabalho',
    telefone: '(11) 98765-4321',
    email: 'fernanda.reis@saude.com.br',
    empresas: 'Construtora Engenharia Ltda',
    status: 'ATIVO',
    horarioAtendimento: 'Seg–Qua 09:00–18:00',
    endereco: 'Av. Paulista, 1200 — São Paulo/SP',
    formacao: 'UNICAMP — Faculdade de Ciências Médicas (2010)',
    certificacoes: ['RQE Medicina do Trabalho', 'ANAMT'],
  ),
  _MockMedico(
    nome: 'Dr. Ricardo Almeida',
    crm: 'CRM/RJ 789012',
    especialidade: 'Otorrinolaringologia / Med. Trabalho',
    telefone: '(21) 97654-3210',
    email: 'ricardo.almeida@orl.com.br',
    empresas: 'Metalúrgica São Paulo',
    status: 'ATIVO',
    horarioAtendimento: 'Ter–Qui 08:00–16:00',
    endereco: 'Rua Augusta, 780 — São Paulo/SP',
    formacao: 'UFRJ — Faculdade de Medicina (2005)',
    certificacoes: [
      'RQE Otorrinolaringologia',
      'RQE Medicina do Trabalho',
      'Audiometria'
    ],
  ),
  _MockMedico(
    nome: 'Dra. Patrícia Mendes',
    crm: 'CRM/MG 345678',
    especialidade: 'Pneumologia / Med. Trabalho',
    telefone: '(31) 96543-2109',
    email: 'patricia.mendes@pneumo.com.br',
    empresas: 'Indústria Química Nacional',
    status: 'INATIVO',
    horarioAtendimento: '—',
    endereco: 'Rua Espírita, 120 — Belo Horizonte/MG',
    formacao: 'UFMG — Faculdade de Medicina (2012)',
    certificacoes: [
      'RQE Pneumologia',
      'RQE Med. Trabalho',
      'Espirometria Ocupacional'
    ],
  ),
  _MockMedico(
    nome: 'Dr. Carlos Eduardo Lima',
    crm: 'CRM/SP 901234',
    especialidade: 'Medicina do Trabalho',
    telefone: '(11) 95432-1098',
    email: 'carlos.lima@trabalho.com.br',
    empresas: 'Construtora Engenharia Ltda, Metalúrgica São Paulo',
    status: 'ATIVO',
    horarioAtendimento: 'Seg–Sex 07:30–16:30',
    endereco: 'Rua XV de Novembro, 340 — Campinas/SP',
    formacao: 'PUC-SP — Faculdade de Medicina (2009)',
    certificacoes: ['RQE Medicina do Trabalho', 'ANAMT', 'Perito Judicial'],
  ),
];

// ═══ Status helpers ═══
class _St {
  final String label;
  final Color color;
  final IconData icon;
  const _St(this.label, this.color, this.icon);
  static _St from(String s) {
    switch (s) {
      case 'ATIVO':
        return const _St(
            'Ativo', Color(0xFF2E7D32), Icons.check_circle_rounded);
      case 'INATIVO':
        return const _St('Inativo', Color(0xFF9E9E9E), Icons.cancel_rounded);
      default:
        return const _St('Pendente', Color(0xFFF9A825), Icons.pending_rounded);
    }
  }
}

// ═══ Page ═══
class MedicosPage extends StatefulWidget {
  const MedicosPage({Key? key}) : super(key: key);
  @override
  State<MedicosPage> createState() => _MedicosPageState();
}

class _MedicosPageState extends State<MedicosPage> {
  String _filter = 'TODOS';
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl
        .addListener(() => setState(() => _query = _searchCtrl.text.trim()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_MockMedico> get _filtered {
    var list = _mockData.toList();
    if (_filter != 'TODOS')
      list = list.where((m) => m.status == _filter).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((m) =>
              m.nome.toLowerCase().contains(q) ||
              m.crm.toLowerCase().contains(q) ||
              m.especialidade.toLowerCase().contains(q) ||
              m.empresas.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;
    final ativos = _mockData.where((m) => m.status == 'ATIVO').length;
    final inativos = _mockData.where((m) => m.status == 'INATIVO').length;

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
              SliverToBoxAdapter(child: _buildHeader(ativos, inativos)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _buildSearchBar(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _buildFilters(ativos, inativos),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${data.length} ${data.length == 1 ? 'médico' : 'médicos'}',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              data.isEmpty
                  ? SliverFillRemaining(child: _buildEmpty())
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: _MedicoCard(m: data[i]),
                        ),
                        childCount: data.length,
                      ),
                    ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }

  // ═══ Header ═══
  Widget _buildHeader(int ativos, int inativos) {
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
              _hdrBtn(Icons.person_add_alt_1_rounded, () {}),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_hospital_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Médicos',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Corpo clínico e especialidades',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              _counter(Icons.verified_rounded, '$ativos', 'Ativos'),
              const SizedBox(width: 8),
              _counter(Icons.cancel_rounded, '$inativos', 'Inativos'),
              const SizedBox(width: 8),
              _counter(Icons.groups_rounded, '${_mockData.length}', 'Total'),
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

  Widget _counter(IconData icon, String val, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(val,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withOpacity(.8), fontSize: 10)),
          ]),
        ),
      );

  // ═══ Search ═══
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [_DT.cardShadow],
      ),
      child: Row(children: [
        const SizedBox(width: 16),
        Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar médico, CRM, especialidade…',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        if (_query.isNotEmpty)
          IconButton(
            icon: Icon(Icons.close_rounded,
                color: Colors.grey.shade500, size: 20),
            splashRadius: 20,
            onPressed: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
          ),
        const SizedBox(width: 8),
      ]),
    );
  }

  // ═══ Filters ═══
  Widget _buildFilters(int ativos, int inativos) {
    Widget chip(String label, String val, int count) {
      final sel = _filter == val;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text('$label ($count)'),
          selected: sel,
          onSelected: (_) => setState(() => _filter = val),
          selectedColor: _DT.accent.withOpacity(.15),
          labelStyle: TextStyle(
            color: sel ? _DT.accent : Colors.grey.shade600,
            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: BorderSide(
              color: sel ? _DT.accent.withOpacity(.4) : Colors.grey.shade300),
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        chip('Todos', 'TODOS', _mockData.length),
        chip('Ativos', 'ATIVO', ativos),
        chip('Inativos', 'INATIVO', inativos),
      ]),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _DT.accent.withOpacity(.08),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.local_hospital_rounded,
              size: 36, color: _DT.accent.withOpacity(.5)),
        ),
        const SizedBox(height: 20),
        const Text('Nenhum médico encontrado',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ═══ Medico Card ═══
class _MedicoCard extends StatelessWidget {
  final _MockMedico m;
  const _MedicoCard({required this.m});

  @override
  Widget build(BuildContext ctx) {
    final st = _St.from(m.status);

    return Container(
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
          onTap: () => _showDetail(ctx),
          child: Column(children: [
            // Accent bar
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: st.color,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(_DT.cardR)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _DT.accent.withOpacity(.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            _initials(m.nome),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _DT.accent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.nome,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(m.crm,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500)),
                            ]),
                      ),
                      _statusChip(st),
                    ]),
                    const SizedBox(height: 14),
                    // Specialty card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _DT.accent.withOpacity(.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _DT.accent.withOpacity(.12)),
                      ),
                      child: Row(children: [
                        Icon(Icons.medical_services_rounded,
                            color: _DT.accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Especialidade',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w500)),
                                Text(m.especialidade,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // Info pills
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _pill(Icons.schedule_rounded, m.horarioAtendimento),
                      _pill(Icons.phone_rounded, m.telefone),
                      _pill(Icons.business_rounded, m.empresas),
                    ]),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts =
        name.replaceAll(RegExp(r'(Dr\.|Dra\.)\s*'), '').trim().split(' ');
    if (parts.length >= 2)
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return parts.first.substring(0, 2).toUpperCase();
  }

  Widget _statusChip(_St st) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: st.color.withOpacity(.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: st.color.withOpacity(.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(st.icon, size: 12, color: st.color),
          const SizedBox(width: 4),
          Text(st.label,
              style: TextStyle(
                  fontSize: 11, color: st.color, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _pill(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: Colors.grey.shade500),
          const SizedBox(width: 4),
          Flexible(
            child: Text(text,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );

  // ═══ Detail ═══
  void _showDetail(BuildContext ctx) {
    final st = _St.from(m.status);

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: .75,
        minChildSize: .5,
        maxChildSize: .95,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
                child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 20),
            // Header
            Row(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: [_DT.hdrStart, _DT.hdrEnd]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(_initials(m.nome),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.nome,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text(m.crm,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600)),
                    ]),
              ),
              _statusChip(st),
            ]),
            const SizedBox(height: 24),
            // Specialty highlight
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _DT.accent.withOpacity(.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _DT.accent.withOpacity(.15)),
              ),
              child: Row(children: [
                Icon(Icons.medical_services_rounded,
                    color: _DT.accent, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Especialidade',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(height: 2),
                        Text(m.especialidade,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ]),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            _detailSection('Informações pessoais', [
              _detailRow('Telefone', m.telefone),
              _detailRow('E-mail', m.email),
              _detailRow('Endereço', m.endereco),
            ]),
            const SizedBox(height: 16),
            _detailSection('Formação', [
              _detailRow('Graduação', m.formacao),
            ]),
            const SizedBox(height: 16),
            _detailSection('Certificações', [
              ...m.certificacoes.map((c) => _certBadge(c)),
            ]),
            const SizedBox(height: 16),
            _detailSection('Vínculo', [
              _detailRow('Empresas', m.empresas),
              _detailRow('Horário', m.horarioAtendimento),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(String title, List<Widget> rows) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...rows,
      ]);

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600))),
          Expanded(
              flex: 3,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _certBadge(String cert) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _DT.accent.withOpacity(.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _DT.accent.withOpacity(.12)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.verified_rounded, size: 14, color: _DT.accent),
            const SizedBox(width: 6),
            Text(cert,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _DT.accent)),
          ]),
        ),
      );
}
